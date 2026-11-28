import json
import logging
import os
import time
import html

import boto3
from botocore.exceptions import ClientError


logger = logging.getLogger()
logger.setLevel(logging.INFO)

REGION = os.environ.get("AWS_REGION", "us-east-1")
TABLE_NAME = os.environ["DYNAMODB_TABLE"]
SES_FROM_EMAIL = os.environ["SES_FROM_EMAIL"]

LEASE_SECONDS = 120
RETENTION_SECONDS = 30 * 24 * 60 * 60

dynamodb = boto3.resource("dynamodb", region_name=REGION)
table = dynamodb.Table(TABLE_NAME)

ses = boto3.client("sesv2", region_name=REGION)


def escape(value):
    return html.escape(str(value if value is not None else ""))


def build_confirmation_email(booking):
    flight = booking.get("flight", {})
    passengers = booking.get("passengers", [])

    passenger_html = "".join(
        f"<li>{escape(p.get('fullName'))}</li>"
        for p in passengers
    )

    passenger_text = ", ".join(
        str(p.get("fullName", ""))
        for p in passengers
    )

    reference = booking.get("reference", "")

    subject = f"Booking confirmed - {reference}"

    html_body = f"""
    <div style="font-family:Arial,sans-serif;max-width:620px;margin:auto">
      <h2>Your SkyBook flight is confirmed</h2>
      <p>Your payment was successful and your booking is confirmed.</p>
      <p><b>Booking reference:</b> {escape(reference)}</p>
      <p><b>Flight:</b> {escape(flight.get('flightNumber'))} -
        {escape(flight.get('origin'))} to
        {escape(flight.get('destination'))}</p>
      <p><b>Departure:</b> {escape(flight.get('departureAt'))}</p>
      <p><b>Passengers:</b></p>
      <ul>{passenger_html}</ul>
      <p><b>Total paid:</b> {escape(booking.get('currency'))}
        {escape(booking.get('totalAmount'))}</p>
      <p>Thank you for choosing SkyBook.</p>
    </div>
    """

    text_body = "\n".join([
        "Your SkyBook flight is confirmed.",
        f"Booking reference: {reference}",
        (
            f"Flight: {flight.get('flightNumber')} "
            f"{flight.get('origin')} to {flight.get('destination')}"
        ),
        f"Departure: {flight.get('departureAt')}",
        f"Passengers: {passenger_text}",
        (
            f"Total paid: {booking.get('currency')} "
            f"{booking.get('totalAmount')}"
        )
    ])

    return subject, html_body, text_body


def build_cancellation_email(booking):
    reference = booking.get("reference", "")
    payment_status = booking.get("paymentStatus", "UNKNOWN")

    refunded = payment_status == "REFUNDED"
    partially_refunded = payment_status == "PARTIALLY_REFUNDED"
    paid_without_refund = payment_status == "SUCCEEDED"

    if refunded:
        payment_message = (
            "Your booking was cancelled and a simulated full refund was "
            "processed because cancellation occurred within 15 minutes "
            "of successful payment."
        )
    elif partially_refunded:
        payment_message = (
            "Your booking was cancelled and a simulated 50% partial refund "
            "was processed because the 15-minute refund window had expired."
        )
    elif paid_without_refund:
        payment_message = (
            "Your booking was cancelled, but the 15-minute refund window "
            "had expired. No automatic refund was processed."
        )
    else:
        payment_message = (
            "Your pending payment was cancelled and reserved seats were released."
        )

    subject = f"Booking cancelled - {reference}"

    html_body = f"""
    <div style="font-family:Arial,sans-serif;max-width:620px;margin:auto">
      <h2>Your SkyBook booking has been cancelled</h2>
      <p><b>Booking reference:</b> {escape(reference)}</p>
      <p><b>Flight:</b> {escape(booking.get('flightNumber'))} -
        {escape(booking.get('origin'))} to
        {escape(booking.get('destination'))}</p>
      <p><b>Payment status:</b> {escape(payment_status)}</p>
      <p>{escape(payment_message)}</p>
      <p>Thank you for choosing SkyBook.</p>
    </div>
    """

    text_body = "\n".join([
        "Your SkyBook booking has been cancelled.",
        f"Booking reference: {reference}",
        (
            f"Flight: {booking.get('flightNumber')} "
            f"{booking.get('origin')} to {booking.get('destination')}"
        ),
        f"Payment status: {payment_status}",
        payment_message
    ])

    return subject, html_body, text_body


def acquire_notification(notification_id):
    now = int(time.time())

    item = {
        "notificationId": notification_id,
        "status": "PROCESSING",
        "leaseUntil": now + LEASE_SECONDS,
        "expiresAt": now + RETENTION_SECONDS,
        "createdAt": now
    }

    try:
        table.put_item(
            Item=item,
            ConditionExpression="attribute_not_exists(notificationId)"
        )

        logger.info("Acquired new notification: %s", notification_id)
        return True

    except ClientError as error:
        if error.response["Error"]["Code"] != "ConditionalCheckFailedException":
            raise

    existing = table.get_item(
        Key={"notificationId": notification_id},
        ConsistentRead=True
    ).get("Item")

    if not existing:
        raise RuntimeError("Notification record disappeared during processing.")

    if existing.get("status") == "SENT":
        logger.info("Skipping already-sent notification: %s", notification_id)
        return False

    try:
        table.update_item(
            Key={"notificationId": notification_id},
            UpdateExpression=(
                "SET #status = :processing, leaseUntil = :lease, "
                "updatedAt = :now"
            ),
            ConditionExpression=(
                "#status = :failed OR "
                "(#status = :processing AND leaseUntil < :now)"
            ),
            ExpressionAttributeNames={
                "#status": "status"
            },
            ExpressionAttributeValues={
                ":processing": "PROCESSING",
                ":failed": "FAILED",
                ":lease": now + LEASE_SECONDS,
                ":now": now
            }
        )

        logger.info("Reacquired notification: %s", notification_id)
        return True

    except ClientError as error:
        if error.response["Error"]["Code"] == "ConditionalCheckFailedException":
            raise RuntimeError(
                f"Notification is already being processed: {notification_id}"
            )

        raise


def mark_sent(notification_id):
    table.update_item(
        Key={"notificationId": notification_id},
        UpdateExpression=(
            "SET #status = :sent, sentAt = :now REMOVE leaseUntil"
        ),
        ConditionExpression="#status = :processing",
        ExpressionAttributeNames={
            "#status": "status"
        },
        ExpressionAttributeValues={
            ":sent": "SENT",
            ":processing": "PROCESSING",
            ":now": int(time.time())
        }
    )


def mark_failed(notification_id, error):
    try:
        table.update_item(
            Key={"notificationId": notification_id},
            UpdateExpression=(
                "SET #status = :failed, leaseUntil = :now, "
                "lastError = :error"
            ),
            ConditionExpression="#status = :processing",
            ExpressionAttributeNames={
                "#status": "status"
            },
            ExpressionAttributeValues={
                ":failed": "FAILED",
                ":processing": "PROCESSING",
                ":now": int(time.time()),
                ":error": str(error)[:500]
            }
        )

    except Exception:
        logger.exception(
            "Could not update failed notification record: %s",
            notification_id
        )


def send_email(recipient, subject, html_body, text_body):
    if not recipient:
        raise ValueError("Notification recipient is missing.")

    response = ses.send_email(
        FromEmailAddress=SES_FROM_EMAIL,
        Destination={
            "ToAddresses": [recipient]
        },
        Content={
            "Simple": {
                "Subject": {
                    "Data": subject,
                    "Charset": "UTF-8"
                },
                "Body": {
                    "Html": {
                        "Data": html_body,
                        "Charset": "UTF-8"
                    },
                    "Text": {
                        "Data": text_body,
                        "Charset": "UTF-8"
                    }
                }
            }
        }
    )

    logger.info("SES accepted email. MessageId: %s", response.get("MessageId"))


def process_message(record):
    message = json.loads(record["body"])

    notification_id = message["notificationId"]
    event_type = message["eventType"]
    recipient = message["recipient"]
    booking = message["booking"]

    if message.get("schemaVersion") != 1:
        raise ValueError("Unsupported notification schema version.")

    if not isinstance(notification_id, str) or not notification_id:
        raise ValueError("Invalid notification ID.")

    if not isinstance(booking, dict):
        raise ValueError("Invalid booking payload.")

    if event_type not in ("BOOKING_CONFIRMED", "BOOKING_CANCELLED"):
        raise ValueError(f"Unsupported event type: {event_type}")

    acquired = acquire_notification(notification_id)

    if not acquired:
        return

    try:
        if event_type == "BOOKING_CONFIRMED":
            subject, html_body, text_body = build_confirmation_email(booking)

        else:
            subject, html_body, text_body = build_cancellation_email(booking)

        send_email(
            recipient,
            subject,
            html_body,
            text_body
        )

        mark_sent(notification_id)

        logger.info("Notification successfully processed: %s", notification_id)

    except Exception as error:
        mark_failed(notification_id, error)
        raise


def lambda_handler(event, context):
    batch_item_failures = []

    for record in event.get("Records", []):
        message_id = record["messageId"]

        try:
            process_message(record)

        except Exception:
            logger.exception("Failed to process SQS message: %s", message_id)

            batch_item_failures.append({
                "itemIdentifier": message_id
            })

    return {
        "batchItemFailures": batch_item_failures
    }

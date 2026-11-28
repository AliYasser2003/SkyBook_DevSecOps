const {
  SQSClient,
  SendMessageCommand
} = require('@aws-sdk/client-sqs');

const region =
  process.env.AWS_REGION ||
  process.env.AWS_DEFAULT_REGION ||
  'us-east-1';

const queueUrl = process.env.SQS_QUEUE_URL;

const sqs = new SQSClient({ region });

async function publishNotification({
  eventType,
  notificationId,
  recipient,
  booking
}) {
  if (!queueUrl) {
    throw new Error('SQS_QUEUE_URL environment variable is required.');
  }

  if (!recipient) {
    throw new Error('Notification recipient is required.');
  }

  if (!notificationId || !eventType || !booking) {
    throw new Error('Invalid notification payload.');
  }

  const message = {
    schemaVersion: 1,
    notificationId,
    eventType,
    recipient,
    booking,
    occurredAt: new Date().toISOString()
  };

  const command = new SendMessageCommand({
    QueueUrl: queueUrl,
    MessageBody: JSON.stringify(message)
  });

  const result = await sqs.send(command);

  return {
    messageId: result.MessageId,
    notificationId
  };
}

async function publishBookingConfirmation({
  bookingId,
  recipient,
  booking
}) {
  return publishNotification({
    eventType: 'BOOKING_CONFIRMED',
    notificationId: `booking-confirmed:${bookingId}`,
    recipient,
    booking
  });
}

async function publishBookingCancellation({
  bookingId,
  recipient,
  booking
}) {
  return publishNotification({
    eventType: 'BOOKING_CANCELLED',
    notificationId: `booking-cancelled:${bookingId}`,
    recipient,
    booking
  });
}

module.exports = {
  publishBookingConfirmation,
  publishBookingCancellation
};

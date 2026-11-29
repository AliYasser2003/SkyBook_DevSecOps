const jwt = require('jsonwebtoken');

const ALLOWED_ROLES = new Set(['CUSTOMER', 'ADMIN']);

module.exports = (req, res, next) => {
  try {
    const token = req.cookies?.flight_session;

    if (!token) {
      return res.status(401).json({
        message: 'Please sign in.'
      });
    }

    // Accept only tokens signed with HS256.
    const decoded = jwt.verify(token, process.env.JWT_SECRET, {
      algorithms: ['HS256']
    });

    // Validate identity and authorization claims.
    const validIdentity =
      Number.isSafeInteger(decoded.id) &&
      decoded.id > 0 &&
      typeof decoded.email === 'string' &&
      decoded.email.length <= 254 &&
      ALLOWED_ROLES.has(decoded.role);

    if (!validIdentity) {
      return res.status(401).json({
        message: 'Invalid session claims. Please sign in again.'
      });
    }

    req.user = {
      id: decoded.id,
      email: decoded.email,
      role: decoded.role
    };

    return next();

  } catch (error) {
    if (error instanceof jwt.JsonWebTokenError) {
      return res.status(401).json({
        message: 'Invalid or expired session. Please sign in again.'
      });
    }

    return next(error);
  }
};

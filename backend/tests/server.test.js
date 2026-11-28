jest.mock('../src/config/db', () => ({
  query: jest.fn()
}));

process.env.JWT_SECRET = 'test-secret-for-skybook-automated-tests-123456';

const request = require('supertest');
const jwt = require('jsonwebtoken');
const app = require('../src/server');
const pool = require('../src/config/db');

describe('SkyBook API', () => {
  afterEach(() => {
    jest.clearAllMocks();
  });

  describe('Health check', () => {
    test('returns 200 when database is connected', async () => {
      pool.query.mockResolvedValue([[], []]);

      const response = await request(app).get('/api/health');

      expect(response.status).toBe(200);
      expect(response.body).toEqual({
        status: 'ok',
        database: 'connected'
      });
    });

    test('returns 500 when database connection fails', async () => {
      pool.query.mockRejectedValue(new Error('Database failed'));

      const errorSpy = jest
        .spyOn(console, 'error')
        .mockImplementation(() => {});

      const response = await request(app).get('/api/health');

      expect(response.status).toBe(500);

      errorSpy.mockRestore();
    });
  });

  describe('404 handling', () => {
    test('returns 404 for an unknown endpoint', async () => {
      const response = await request(app).get('/api/unknown');

      expect(response.status).toBe(404);
      expect(response.body.message).toBe(
        'API endpoint not found.'
      );
    });
  });

  describe('Security headers', () => {
    test('includes Helmet security headers', async () => {
      pool.query.mockResolvedValue([[], []]);

      const response = await request(app).get('/api/health');

      expect(response.headers['x-content-type-options'])
        .toBe('nosniff');
    });
  });

  describe('Authentication and authorization', () => {
    test('rejects unauthenticated users from booking endpoints', async () => {
      const response = await request(app)
        .get('/api/bookings');

      expect(response.status).toBe(401);
      expect(response.body.message).toBe('Please sign in.');
    });

    test('rejects CUSTOMER users from admin flight creation', async () => {
      const token = jwt.sign(
        {
          id: 1,
          email: 'customer@example.com',
          role: 'CUSTOMER'
        },
        process.env.JWT_SECRET,
        { expiresIn: '15m' }
      );

      const response = await request(app)
        .post('/api/flights')
        .set('Cookie', `flight_session=${token}`)
        .send({});

      expect(response.status).toBe(403);
      expect(response.body.message).toBe(
        'Administrator access required.'
      );
    });

    test('rejects malformed JWT tokens', async () => {
      const response = await request(app)
        .get('/api/bookings')
        .set('Cookie', 'flight_session=invalid-token');

      expect(response.status).toBe(401);
    });

    test('rejects expired JWT tokens', async () => {
      const token = jwt.sign(
        { id: 1, email: 'customer@example.com', role: 'CUSTOMER' },
        process.env.JWT_SECRET,
        { expiresIn: -1 }
      );

      const response = await request(app)
        .get('/api/bookings')
        .set('Cookie', `flight_session=${token}`);

      expect(response.status).toBe(401);
    });

    test('rejects unsupported JWT algorithms', async () => {
      const token = jwt.sign(
        { id: 1, email: 'customer@example.com', role: 'CUSTOMER' },
        process.env.JWT_SECRET,
        { algorithm: 'HS384', expiresIn: '15m' }
      );

      const response = await request(app)
        .get('/api/bookings')
        .set('Cookie', `flight_session=${token}`);

      expect(response.status).toBe(401);
    });

    test('rejects JWT tokens with invalid roles', async () => {
      const token = jwt.sign(
        { id: 1, email: 'customer@example.com', role: 'SUPERADMIN' },
        process.env.JWT_SECRET,
        { expiresIn: '15m' }
      );

      const response = await request(app)
        .get('/api/bookings')
        .set('Cookie', `flight_session=${token}`);

      expect(response.status).toBe(401);
    });

    test('rejects CUSTOMER access to admin booking endpoints', async () => {
      const token = jwt.sign(
        { id: 1, email: 'customer@example.com', role: 'CUSTOMER' },
        process.env.JWT_SECRET,
        { expiresIn: '15m' }
      );

      const response = await request(app)
        .get('/api/bookings/admin/all')
        .set('Cookie', `flight_session=${token}`);

      expect(response.status).toBe(403);
    });

  });


  describe('Authentication input validation', () => {
    test('rejects registration with missing fields', async () => {
      const response = await request(app)
        .post('/api/auth/register')
        .send({});

      expect(response.status).toBe(400);
    });

    test('rejects invalid email during registration', async () => {
      const response = await request(app)
        .post('/api/auth/register')
        .send({
          fullName: 'Test User',
          email: 'invalid-email',
          password: 'StrongPassword123'
        });

      expect(response.status).toBe(400);
    });

    test('rejects names longer than 100 characters', async () => {
      const response = await request(app)
        .post('/api/auth/register')
        .send({
          fullName: 'A'.repeat(101),
          email: 'test@example.com',
          password: 'StrongPassword123'
        });

      expect(response.status).toBe(400);
    });

    test('rejects passwords longer than bcrypt byte limit', async () => {
      const response = await request(app)
        .post('/api/auth/register')
        .send({
          fullName: 'Test User',
          email: 'test@example.com',
          password: 'é'.repeat(37)
        });

      expect(response.status).toBe(400);
    });

    test('rejects malformed login requests', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({
          email: 'invalid-email',
          password: 'short'
        });

      expect(response.status).toBe(400);
    });
  });

});

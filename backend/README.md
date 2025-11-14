# SafeLogin Backend API

Backend API for SafeLogin authentication system with user registration, login and password recovery.

## Features

- User authentication and authorization
- Secure password handling
- Multi-tenancy support
- RESTful API architecture
- TypeScript implementation
- SQL Server database integration

## Technology Stack

- **Runtime**: Node.js
- **Language**: TypeScript
- **Framework**: Express.js
- **Database**: Microsoft SQL Server
- **Validation**: Zod

## Project Structure

```
src/
├── api/                    # API controllers
│   └── v1/                 # API version 1
│       ├── external/       # Public endpoints
│       └── internal/       # Authenticated endpoints
├── routes/                 # Route definitions
├── middleware/             # Express middleware
├── services/               # Business logic
├── utils/                  # Utility functions
├── instances/              # Service instances
├── config/                 # Configuration
└── server.ts               # Application entry point
```

## Getting Started

### Prerequisites

- Node.js 18+ installed
- SQL Server instance available
- npm or yarn package manager

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   npm install
   ```

3. Configure environment variables:
   ```bash
   cp .env.example .env
   ```
   Edit `.env` with your database credentials and configuration

4. Run database migrations (to be implemented)

### Development

Start the development server:
```bash
npm run dev
```

The API will be available at `http://localhost:3000`

### Production Build

Build the project:
```bash
npm run build
```

Start the production server:
```bash
npm start
```

## API Documentation

### Base URL

- Development: `http://localhost:3000/api/v1`
- Production: `https://api.yourdomain.com/api/v1`

### Health Check

```
GET /health
```

Returns API health status.

### API Endpoints

Endpoints will be documented as features are implemented.

## Environment Variables

| Variable | Description | Default |
|----------|-------------|----------|
| NODE_ENV | Environment mode | development |
| PORT | Server port | 3000 |
| DB_SERVER | Database server | localhost |
| DB_PORT | Database port | 1433 |
| DB_USER | Database user | sa |
| DB_PASSWORD | Database password | - |
| DB_NAME | Database name | SafeLogin |
| DB_ENCRYPT | Enable encryption | true |
| BCRYPT_ROUNDS | Password hashing rounds | 10 |

## Security

- Helmet.js for security headers
- CORS configuration
- Request validation with Zod
- Multi-tenancy data isolation
- Secure password hashing (to be implemented)

## Contributing

Feature implementations should follow the established architecture patterns and coding standards documented in the knowledge base.

## License

ISC
# Backend Server

A backend API server built with Hono, featuring authentication, calendar management, user management, and group functionality. Uses PostgreSQL for data storage and Redis for caching.

## Prerequisites

- **Node.js** (v18 or higher) or **Bun** (latest version)
- **PostgreSQL** database
- **Redis** server
- **npm**, **yarn**, or **bun** package manager

## Installation

### Using Bun (Recommended)

1. Install dependencies:
```sh
bun install
```

### Using Node.js

1. Install dependencies:
```sh
npm install
# or
yarn install
```

## Environment Setup

Create a `.env` file in the root directory with the following variables:

```env
PORT=3000
DATABASE_URL=postgresql://user:password@localhost:5432/database_name
ACCESS_TOKEN_SECRET=your_access_token_secret
REFRESH_TOKEN_SECRET=your_refresh_token_secret
SALT_ROUNDS=10
REDIS_URL=redis://localhost:6379
```

**Required Environment Variables:**
- `DATABASE_URL` - PostgreSQL connection string
- `ACCESS_TOKEN_SECRET` - Secret key for JWT access tokens
- `REFRESH_TOKEN_SECRET` - Secret key for JWT refresh tokens
- `SALT_ROUNDS` - Number of rounds for bcrypt password hashing
- `REDIS_URL` - Redis connection URL

**Optional:**
- `PORT` - Server port (defaults to 3000)

## Database Setup

1. Make sure PostgreSQL is running and accessible
2. Run database migrations:
```sh
# Using Bun
bun run db:migrate

# Using Node.js
npm run db:migrate
# or
yarn db:migrate
```

Alternatively, you can push the schema directly:
```sh
# Using Bun
bun run db:push

# Using Node.js
npm run db:push
```

## Running the Server

### Using Bun (Recommended)

Start the development server with hot reload:
```sh
bun run dev
```

### Using Node.js

First, you'll need to use a TypeScript runner. The project includes `tsx` as a dev dependency:

```sh
# Using npm
npx tsx src/index.ts

# Using yarn
yarn tsx src/index.ts
```

Or add a script to `package.json`:
```json
"scripts": {
  "dev": "tsx watch src/index.ts",
  "start": "tsx src/index.ts"
}
```

Then run:
```sh
npm run dev
# or
yarn dev
```

## Accessing the Server

Once the server is running, it will be available at:
```
http://localhost:3000
```

## Available Scripts

- `dev` - Start development server with hot reload (Bun only)
- `db:generate` - Generate database migrations
- `db:migrate` - Run database migrations
- `db:push` - Push schema changes directly to database
- `db:studio` - Open Drizzle Studio for database management

## Project Structure

```
src/
├── cache/          # Redis caching utilities
├── config/         # Configuration files
├── data/           # Static data
├── database/       # Database schema and migrations
├── routes/         # API routes
│   ├── api/        # Protected API endpoints
│   └── auth/       # Authentication routes
├── utils/          # Utility functions
└── websockets/     # WebSocket handlers
```

## API Endpoints

- `/` - Health check endpoint
- `/auth/*` - Authentication endpoints (public)
- `/api/*` - Protected API endpoints (require JWT authentication)
  - `/api/calendar` - Calendar management
  - `/api/user` - User management
  - `/api/group` - Group management

## Technologies Used

- **Hono** - Web framework
- **Drizzle ORM** - TypeScript ORM
- **PostgreSQL** - Database
- **Redis** - Caching
- **JWT** - Authentication
- **Zod** - Schema validation
- **bcrypt** - Password hashing

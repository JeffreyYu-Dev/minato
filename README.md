# Minato Calendar Application

A full-stack calendar application built as an OOP assignment, featuring a modern Qt6/QML frontend and a TypeScript backend API. Minato provides comprehensive calendar management with event scheduling, task tracking, conflict detection, and collaborative calendar sharing.

## 📋 Table of Contents

- [Overview](#overview)
- [Project Structure](#project-structure)
- [Features](#features)
- [Technology Stack](#technology-stack)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
  - [Backend Setup](#backend-setup)
  - [Frontend Setup](#frontend-setup)
- [Running the Application](#running-the-application)
- [Project Architecture](#project-architecture)
- [API Documentation](#api-documentation)
- [Testing](#testing)
- [Development](#development)
- [Contributors](#contributors)

## 🎯 Overview

Minato is a collaborative calendar application that allows users to:
- Manage personal and shared calendars
- Create, edit, and delete events and tasks
- Detect scheduling conflicts automatically
- Organize items with custom categories
- Share calendars with other users
- Import schedules from external sources (UWO integration)

The application follows a client-server architecture with a Qt6-based desktop frontend communicating with a RESTful API backend.

## 📁 Project Structure

```
oop-assignment-2-jeffrey-and-saifi/
├── code/
│   ├── backend/              # TypeScript/Node.js API server
│   │   ├── src/
│   │   │   ├── routes/       # API endpoints
│   │   │   ├── database/     # Database schemas and migrations
│   │   │   ├── cache/        # Redis caching
│   │   │   ├── utils/        # Utility functions
│   │   │   └── websockets/   # WebSocket handlers
│   │   ├── package.json
│   │   └── README.md
│   │
│   └── frontend/             # C++/QML Qt6 application
│       ├── features/         # Core application features
│       ├── ui/              # QML user interface
│       ├── include/         # C++ header files
│       ├── utils/           # Utility functions
│       ├── tests/           # Unit tests
│       ├── CMakeLists.txt
│       └── README.md
│
├── docs/                     # Project documentation
│   └── deliverable_2/
│
└── README.md                 # This file
```

## ✨ Features

### Authentication & Security
- **User Registration & Login**: Secure account creation and authentication
- **JWT Token Management**: Access and refresh token system with automatic renewal
- **Password Recovery**: Account recovery with recovery codes
- **Session Management**: Persistent login sessions

### Calendar Management
- **Multiple Calendar Views**: Day, Week, Month, and Year views
- **Event Management**: Full CRUD operations for calendar events
- **Task Management**: Task creation with deadlines and priorities
- **Category System**: Custom categories for organizing events and tasks
- **Conflict Detection**: Automatic detection of scheduling conflicts
- **Calendar Sharing**: Multi-user calendar support with member permissions
- **UWO Schedule Integration**: Import schedules from Western University

### User Interface
- **Modern QML Design**: Clean and intuitive interface built with Qt6
- **Theme Support**: Customizable themes (Catppuccin Mocha default)
- **Responsive Components**: Reusable UI components (modals, dropdowns, inputs)
- **Profile Management**: User profile page with settings
- **Real-time Updates**: WebSocket support for live updates

## 🛠 Technology Stack

### Backend
- **Runtime**: Bun (Node.js compatible)
- **Framework**: Hono (lightweight web framework)
- **Database**: PostgreSQL with Drizzle ORM
- **Caching**: Redis (ioredis)
- **Authentication**: JWT (JSON Web Tokens)
- **Validation**: Zod
- **Password Hashing**: bcrypt

### Frontend
- **Framework**: Qt6 6.8 (Quick, Core, Network)
- **Language**: C++17
- **UI**: QML (Qt Modeling Language)
- **Build System**: CMake 3.16+
- **Testing**: GoogleTest & GoogleMock
- **HTTP Client**: Qt Network module

## 📦 Prerequisites

### Backend Requirements
- **Bun** (recommended) or **Node.js** v18+
- **PostgreSQL** database
- **Redis** server
- **npm**, **yarn**, or **bun** package manager

### Frontend Requirements
- **CMake** 3.16 or higher
- **Qt6** 6.8 or higher with:
  - Qt6::Quick
  - Qt6::Core
  - Qt6::Network
- **C++ Compiler** with C++17 support (GCC, Clang, or MSVC)
- **GoogleTest & GoogleMock** (optional, for testing)

### Installing Qt6

#### Linux
```bash
# Ubuntu/Debian
sudo apt-get install qt6-base-dev qt6-declarative-dev qt6-tools-dev

# Arch Linux
sudo pacman -S qt6-base qt6-declarative qt6-tools

# Fedora
sudo dnf install qt6-qtbase-devel qt6-qtdeclarative-devel qt6-qttools-devel
```

#### macOS
```bash
brew install qt@6
```

#### Windows
Download and install Qt6 from [qt.io](https://www.qt.io/download)

## 🚀 Getting Started

### Backend Setup

1. **Navigate to the backend directory:**
```bash
cd code/backend
```

2. **Install dependencies:**
```bash
# Using Bun (Recommended)
bun install

# Using Node.js
npm install
# or
yarn install
```

3. **Set up environment variables:**
Create a `.env` file in `code/backend/`:
```env
PORT=3000
DATABASE_URL=postgresql://user:password@localhost:5432/database_name
ACCESS_TOKEN_SECRET=your_access_token_secret
REFRESH_TOKEN_SECRET=your_refresh_token_secret
SALT_ROUNDS=10
REDIS_URL=redis://localhost:6379
```

4. **Set up the database:**
```bash
# Make sure PostgreSQL is running
# Run migrations
bun run db:migrate
# or
npm run db:migrate
```

5. **Start the backend server:**
```bash
# Using Bun
bun run dev

# Using Node.js
npm run dev
```

The backend API will be available at `http://localhost:3000`

### Frontend Setup

1. **Navigate to the frontend directory:**
```bash
cd code/frontend
```

2. **Configure the build:**
```bash
cmake -B build -DCMAKE_BUILD_TYPE=Release
```

3. **Build the application:**
```bash
cmake --build build
```

4. **Configure the application:**
Create or modify `config.ini` in `code/frontend/`:
```ini
[api]
url=http://localhost:3000

[app]
name=Minato

[storage_keys]
accessTokenKey=accessToken
refreshTokenKey=refreshToken

[ui]
defaultTheme=Mocha

[window]
height=600
width=900
```

## 🏃 Running the Application

### Quick Start

1. **Start the backend server** (in `code/backend/`):
```bash
bun run dev
```

2. **Run the frontend application** (in `code/frontend/`):
```bash
# Linux/Unix
./run.bash

# macOS
./run.zsh

# Manual
cmake --build build && ./build/appMinato
```

### Running from Build Directory

```bash
cd code/frontend/build
./appMinato
```

## 🏗 Project Architecture

### Backend Architecture

The backend follows a modular structure:
- **Routes**: Organized by feature (auth, calendar, user, group)
- **Database**: Drizzle ORM with PostgreSQL
- **Caching**: Redis for token and data caching
- **Authentication**: JWT-based with refresh tokens
- **WebSockets**: Real-time communication support

### Frontend Architecture

The frontend uses a feature-based architecture:
- **Features**: Core business logic (auth, calendar, profile)
- **State Management**: AppState singleton for global state
- **UI Components**: Reusable QML components
- **Pages**: Application views (login, calendar, profile)
- **Utils**: HTTP client, JWT decoder, configuration

### Communication

- **RESTful API**: HTTP/HTTPS for standard operations
- **WebSockets**: Real-time updates and notifications
- **JWT Tokens**: Secure authentication and authorization

## 📡 API Documentation

### Authentication Endpoints
- `POST /auth/register` - User registration
- `POST /auth/login` - User login
- `POST /auth/logout` - User logout
- `POST /auth/refresh` - Refresh access token
- `POST /auth/recover` - Password recovery

### Protected API Endpoints (require JWT)
- `GET /api/calendar` - Get user calendars
- `POST /api/calendar` - Create calendar
- `PUT /api/calendar/:id` - Update calendar
- `DELETE /api/calendar/:id` - Delete calendar
- `GET /api/user` - Get user profile
- `PUT /api/user` - Update user profile
- `GET /api/group` - Get user groups
- `POST /api/group` - Create group

For detailed API documentation, see [code/backend/README.md](code/backend/README.md)

## 🧪 Testing

### Backend Testing
Backend testing can be done using REST clients or automated test suites. See `code/backend/test.rest` for example requests.

### Frontend Testing

**Build tests:**
```bash
cd code/frontend
cmake -B build -DBUILD_TESTS=ON
cmake --build build
```

**Run tests:**
```bash
cd build
ctest --output-on-failure

# Run specific test suites
./tests/auth_tests
./tests/task_tests
```

For detailed test documentation, see [code/frontend/tests/README.md](code/frontend/tests/README.md)

## 💻 Development

### Backend Development

**Available scripts:**
- `dev` - Start development server with hot reload (Bun)
- `db:generate` - Generate database migrations
- `db:migrate` - Run database migrations
- `db:push` - Push schema changes directly to database
- `db:studio` - Open Drizzle Studio for database management

**Adding new features:**
1. Create routes in `src/routes/api/` or `src/routes/auth/`
2. Define database schemas in `src/database/schemas/`
3. Generate migrations: `bun run db:generate`
4. Run migrations: `bun run db:migrate`

### Frontend Development

**Code Style:**
- Follow Qt coding conventions
- Use meaningful variable and function names
- Document complex logic with comments
- Maintain consistent indentation

**Adding new features:**
1. **C++ Backend**: Add implementation in `features/` directory
2. **QML Frontend**: Add UI components in `ui/components/` or pages in `ui/pages/`
3. **Headers**: Place header files in `include/` directory
4. **CMake**: Update `CMakeLists.txt` to include new source files

**Key Components:**
- **AppState**: Singleton for global application state management
- **CalendarController**: Main controller for calendar operations
- **Auth**: Handles authentication and authorization
- **HTTP**: Utility class for API communication
- **ConflictDetector**: Detects scheduling conflicts between events

**Debugging:**
```bash
export QT_LOGGING_RULES="*.debug=true"
./build/appMinato
```

## 👥 Contributors

- **Jeffrey** - Project contributor
- **Saifi** - Project contributor

## 📝 Notes

- The frontend requires the backend API server to be running (default: `http://localhost:3000`)
- JWT tokens are stored securely using Qt's QSettings
- The application supports multiple calendar views and concurrent operations
- All user data is managed through the AppState singleton for consistent state management
- Database migrations should be run before starting the backend server

## 📄 License

[Add your license information here]

---

**Built with ❤️ using Qt6, QML, TypeScript, and modern web technologies**

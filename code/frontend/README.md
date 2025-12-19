# Minato Calendar Application

A modern, feature-rich calendar application built with Qt6 and QML, designed for managing events, tasks, and schedules with an intuitive user interface.

## 📋 Table of Contents

- [Features](#-features)
- [Technology Stack](#-technology-stack)
- [Prerequisites](#-prerequisites)
- [Installation](#-installation)
- [Configuration](#-configuration)
- [Running the Application](#-running-the-application)
- [Project Structure](#-project-structure)
- [Testing](#-testing)
- [Development](#-development)

## ✨ Features

### Authentication & Security
- **User Authentication**: Secure sign-in and sign-up functionality
- **JWT Token Management**: Automatic token refresh and secure storage
- **Password Recovery**: Account recovery system
- **Session Management**: Persistent login with token validation

### Calendar Management
- **Multiple Calendar Views**: Day, Week, Month, and Year views
- **Event Management**: Create, edit, and delete calendar events
- **Task Management**: Comprehensive task tracking with deadlines
- **Category System**: Organize events and tasks with custom categories
- **Conflict Detection**: Automatic detection of scheduling conflicts
- **Calendar Sharing**: Multi-calendar support with member permissions

### User Interface
- **Modern Design**: Clean and intuitive QML-based interface
- **Theme Support**: Customizable themes (default: Catppuccin Mocha)
- **Responsive Layout**: Adaptive UI components
- **Custom Components**: Reusable UI elements (buttons, modals, dropdowns, etc.)
- **Profile Management**: User profile page with avatar support

### Additional Features
- **RESTful API Integration**: Seamless backend communication
- **State Management**: Centralized application state with AppState singleton
- **Configuration Management**: Flexible configuration via INI files
- **Font Support**: JetBrains Mono font integration

## 🛠 Technology Stack

- **Framework**: Qt6 6.8 (Quick, Core, Network)
- **Language**: C++17
- **UI**: QML (Qt Modeling Language)
- **Build System**: CMake 3.16+
- **Testing**: GoogleTest & GoogleMock
- **HTTP Client**: Qt Network module

## 📦 Prerequisites

Before building and running Minato, ensure you have the following installed:

- **CMake** 3.16 or higher
- **Qt6** 6.8 or higher with the following components:
  - Qt6::Quick
  - Qt6::Core
  - Qt6::Network
- **C++ Compiler** with C++17 support (GCC, Clang, or MSVC)
- **Git** (for cloning the repository)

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

## 🚀 Installation

1. **Clone the repository** (if not already done):
```bash
git clone <repository-url>
cd code/frontend
```

2. **Configure the build**:
```bash
cmake -B build -DCMAKE_BUILD_TYPE=Release
```

3. **Build the application**:
```bash
cmake --build build
```

4. **Install** (optional):
```bash
cmake --install build
```

## ⚙️ Configuration

The application uses a `config.ini` file for configuration. Create or modify `config.ini` in the project root:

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
height=400
width=800
```

### Configuration Options

- **`api/url`**: Backend API endpoint URL
- **`app/name`**: Application name
- **`storage_keys/accessTokenKey`**: Key for storing access tokens
- **`storage_keys/refreshTokenKey`**: Key for storing refresh tokens
- **`ui/defaultTheme`**: Default UI theme (e.g., "Mocha")
- **`window/height`**: Default window height in pixels
- **`window/width`**: Default window width in pixels

## 🏃 Running the Application

### Quick Start

**Linux/Unix:**
```bash
./run.bash
```

**macOS:**
```bash
./run.zsh
```

**Manual Run:**
```bash
cmake --build build && ./build/appMinato
```

### Running from Build Directory

```bash
cd build
./appMinato
```

## 📁 Project Structure

```
frontend/
├── config/                 # Configuration management
│   └── config.cpp
├── features/               # Core application features
│   ├── auth/              # Authentication logic
│   ├── calendar/          # Calendar, events, tasks, conflicts
│   └── profile/           # User profile management
├── include/               # Header files
│   ├── appState.h         # Application state singleton
│   ├── auth.h             # Authentication interface
│   ├── calendarController.h
│   ├── conflictDetector.h
│   ├── event.h
│   ├── task.h
│   └── ...
├── state/                 # State management implementation
│   └── appState.cpp
├── ui/                    # QML user interface
│   ├── assets/           # Fonts, icons, resources
│   ├── components/       # Reusable UI components
│   ├── pages/           # Application pages
│   │   ├── login/       # Login page
│   │   ├── register/    # Registration page
│   │   ├── main/        # Main calendar interface
│   │   │   ├── calendar/    # Calendar views
│   │   │   ├── sidebar/     # Sidebar components
│   │   │   └── rightSidebar/ # Data sidebar
│   │   ├── profile/     # Profile page
│   │   └── recovery/    # Password recovery
│   └── themes/          # Theme definitions
├── utils/               # Utility functions
│   ├── http.cpp        # HTTP client
│   └── jwtDecoder.cpp  # JWT token decoder
├── tests/              # Unit tests
│   ├── auth/          # Authentication tests
│   ├── task/          # Task tests
│   └── README.md      # Test documentation
├── CMakeLists.txt     # Build configuration
├── Main.qml          # Main QML entry point
├── main.cpp          # Application entry point
├── config.ini        # Configuration file
└── README.md         # This file
```

## 🧪 Testing

The project includes comprehensive unit tests using GoogleTest and GoogleMock.

### Building Tests

Tests are built automatically if GoogleTest and GoogleMock are found:

```bash
cmake -B build -DBUILD_TESTS=ON
cmake --build build
```

### Running Tests

**Run all tests:**
```bash
cd build
ctest --output-on-failure
```

**Run specific test suites:**
```bash
# Authentication tests
./build/tests/auth_tests

# Task tests
./build/tests/task_tests
```

**Run with verbose output:**
```bash
./build/tests/task_tests --gtest_color=yes
```

**Run specific test cases:**
```bash
./build/tests/task_tests --gtest_filter=TaskTest.SetTitle*
```

### Test Coverage

- **Task Class**: 35+ tests covering constructors, property setters, validation, and edge cases
- **Auth Class**: 25+ tests covering sign-in/sign-up, logout, token management, and security

For detailed test documentation, see [tests/README.md](tests/README.md) and [tests/TEST_REPORT.md](tests/TEST_REPORT.md).

## 💻 Development

### Code Style

- Follow Qt coding conventions
- Use meaningful variable and function names
- Document complex logic with comments
- Maintain consistent indentation (spaces or tabs as per project standard)

### Adding New Features

1. **C++ Backend**: Add implementation in `features/` directory
2. **QML Frontend**: Add UI components in `ui/components/` or pages in `ui/pages/`
3. **Headers**: Place header files in `include/` directory
4. **CMake**: Update `CMakeLists.txt` to include new source files

### Key Components

- **AppState**: Singleton for global application state management
- **CalendarController**: Main controller for calendar operations
- **Auth**: Handles authentication and authorization
- **HTTP**: Utility class for API communication
- **ConflictDetector**: Detects scheduling conflicts between events

### Debugging

Enable debug output by setting the `QT_LOGGING_RULES` environment variable:

```bash
export QT_LOGGING_RULES="*.debug=true"
./build/appMinato
```

## 📝 Notes

- The application requires a backend API server running (default: `http://localhost:3000`)
- JWT tokens are stored securely using Qt's QSettings
- The application supports multiple calendar views and can handle concurrent operations
- All user data is managed through the AppState singleton for consistent state management

## 🤝 Contributing

1. Create a feature branch
2. Make your changes
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## 📄 License

[Add your license information here]

---

**Built with ❤️ using Qt6 and QML**

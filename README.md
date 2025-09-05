# Omada Take Home Test

A modern Rails 8.0.2 application with Tailwind CSS, featuring Turbo, Stimulus, and the new Solid Cache/Queue/Cable stack for efficient background processing and caching.

## Table of Contents

- [Requirements](#requirements)
- [Quick Start](#quick-start)
- [Development Setup](#development-setup)
  - [Option 1: Dev Containers (Recommended)](#option-1-dev-containers-recommended)
  - [Option 2: Local Setup](#option-2-local-setup)
- [Database Configuration](#database-configuration)
- [Running the Application](#running-the-application)
- [Testing](#testing)
- [Development Tools](#development-tools)

## Requirements

### System Dependencies

- **Ruby:** 3.4.2 (see `.ruby-version`)
- **Rails:** 8.0.2
- **Node.js:** For asset compilation (if not using dev containers)
- **SQLite3:** Database (zero-setup required)
- **Git:** Version control

### Database Support

This application uses **SQLite3** for all environments - no external database setup required!

## Quick Start

**🚀 Recommended: Using Cursor with Dev Containers**

The fastest way to get started is using Cursor with our pre-configured dev container:

1. **Install [Cursor](https://cursor.sh/)** - An AI-powered code editor built on VS Code
2. **Install [Docker Desktop](https://www.docker.com/products/docker-desktop/)**
3. **Clone and open:**
   ```bash
   git clone <your-repo-url>
   cd omada-take-home-test
   cursor .
   ```
4. **When prompted, click "Reopen in Container"** or use `Ctrl/Cmd + Shift + P` → "Dev Containers: Reopen in Container"

That's it! The container will automatically set up everything you need and the app will be running at [http://localhost:3000](http://localhost:3000).

**Alternative: Traditional Setup**

If you prefer a local setup or can't use containers:

```bash
unzip take_home_test.zip
cd take_home_test
bin/setup
bin/dev
```

This will install dependencies, set up the database, and start the development server.

## Development Setup

### Option 1: Dev Containers (Recommended)

The project includes a complete dev container setup with all dependencies pre-configured.

#### Prerequisites
- Docker Desktop
- **Cursor** (recommended) or Visual Studio Code with Dev Containers extension

#### Setup Steps
1. Open in Cursor (`cursor .`) or VS Code
3. When prompted, click "Reopen in Container" or use `Ctrl/Cmd + Shift + P` → "Dev Containers: Reopen in Container"
4. The container will automatically:
   - Install Ruby 3.4.2 and all gems
   - Set up the database
   - Install helpful development extensions
   - Forward port 3000 for local access

#### Dev Container Features
- Pre-configured Ruby development environment
- Automatic gem installation
- Database setup
- Development extensions for Ruby/Rails:
  - Ruby LSP
  - ERB formatter
  - Rails DB Schema viewer
  - Rails snippets
- **With Cursor**: AI-powered coding assistance and chat built-in

### Option 2: Local Setup

#### Prerequisites
1. **Install Ruby 3.4.2**
   - Using rbenv: `rbenv install 3.4.2 && rbenv local 3.4.2`
   - Using rvm: `rvm install 3.4.2 && rvm use 3.4.2`

2. **Install system dependencies**
   ```bash
   # macOS
   brew install sqlite3
   
   # Ubuntu/Debian
   sudo apt-get update
   sudo apt-get install sqlite3 libsqlite3-dev
   
   # CentOS/RHEL/Fedora
   sudo dnf install sqlite sqlite-devel
   ```

#### Setup Steps
1. Install dependencies
   ```bash
   bundle install
   ```

3. Set up the database
   ```bash
   bin/rails db:prepare
   ```

4. Install Foreman (for running multiple processes)
   ```bash
   gem install foreman
   ```

## Database Configuration

The application uses SQLite3 for all environments with zero configuration required:

- **Development:** `storage/development.sqlite3`
- **Test:** `storage/test.sqlite3`

### Database Commands
```bash
# Create and migrate database
bin/rails db:create db:migrate

# Reset database (drops and recreates)
bin/rails db:reset

# Run database console
bin/rails dbconsole
```

## Running the Application

### Development Server
The application uses Foreman to run multiple processes simultaneously:

```bash
# Start all development processes (web server + CSS watching)
bin/dev

# Or manually start individual processes:
bin/rails server                    # Web server (port 3000)
bin/rails tailwindcss:watch        # Tailwind CSS compilation
```

The application will be available at [http://localhost:3000](http://localhost:3000)

### Available Processes
- **Web server:** Rails application server (Puma)
- **CSS watcher:** Automatically compiles Tailwind CSS changes

### Debug Support
The development environment includes remote debugging support:
- Set breakpoints using `debugger` in your code
- Debug sessions are automatically configured for remote access

## Testing

### Test Suite
The application uses Rails' built-in testing framework with:
- **Unit tests:** Standard Rails model/controller tests
- **System tests:** Browser-based integration tests using Selenium
- **Parallel testing:** Tests run in parallel for faster execution

### Running Tests
```bash
# Run all tests
bin/rails test

# Run system tests
bin/rails test:system

# Run specific test file
bin/rails test test/models/user_test.rb

# Run tests with coverage
COVERAGE=true bin/rails test

# Prepare test database
bin/rails db:test:prepare
```

### Test Database
- Uses SQLite3 by default: `storage/test.sqlite3`
- Automatically reset between test runs
- Configured for parallel execution

## Development Tools

### Rails Console
```bash
# Development console
bin/rails console
```

### Database Tools
```bash
# Database console
bin/rails dbconsole

# View database schema
cat db/schema.rb

# Generate migration
bin/rails generate migration AddColumnToTable column:type
```

### Asset Management
```bash
# Precompile assets
bin/rails assets:precompile

# Clean compiled assets
bin/rails assets:clobber

# Watch Tailwind CSS changes
bin/rails tailwindcss:watch
```

## Architecture Notes

### Modern Rails Stack
- **Rails 8.0.2:** Latest Rails with performance improvements
- **Solid Cache/Queue/Cable:** New Rails 8 background processing stack
- **Importmap:** Modern JavaScript without bundling
- **Turbo + Stimulus:** Hotwire for SPA-like experience
- **Tailwind CSS:** Utility-first styling

### Background Jobs
- **Solid Queue:** Database-backed job processor
- **Solid Cable:** Database-backed Action Cable adapter  
- **Solid Cache:** Database-backed Rails cache

---

## Getting Help

- Check the [Rails Guides](https://guides.rubyonrails.org/) for Rails-specific questions
- Review the [Tailwind CSS documentation](https://tailwindcss.com/docs) for styling

## 💡 For Take-Home Test Candidates

**Want to stand out?** These are our company values. If you can weave them into your implementation, you'll make a great impression:

**🔍 Seek Context**  
To understand before acting, building strong connections and doing thorough upfront research to speed up progress.

**🚀 Act Boldly**  
To drive innovation, solve problems, and create new opportunities for its members and customers.

**🎯 Deliver Results**  
To focus on impact and outcomes, setting a high standard and taking pride in work without fear of failure.

**🤝 Succeed Together**  
To prioritize the company's progress, fostering collaboration and celebrating shared achievements.

**❤️ Remember Why We're Here**  
To remain focused on the mission of inspiring lifelong health, pushing through challenges to achieve a worthwhile outcome.

**🤲 Cultivate Trust**  
To build relationships through attentive listening, mutual support, and open, honest communication.

Happy coding! 🚀

# Billing System

Thank you for participating in our take-home interview exercise. This project is designed to let you show off your skills in developing a real world application. We understand that your time is valuable, so we recommend that you spend no more than two hours on this assignment. Focus on demonstrating your thought process and approach, even if you do not completely finish the task. It's perfectly acceptable to leave parts of the assignment unfinished. Prioritize quality over quantity in your submission.

## Table of Contents

- [Guidelines](#guidelines)
- [Project Overview / Requirements](#project-overview)
- [Setup](#setup)
- [Running the Application](#running-the-application)
- [Testing](#testing)
- [Development Tools](#development-tools)

## Guidelines
1. Complete this exercise independently.
2. Use any tools and resources you typically use in your daily work. This includes AI coding assistants like GitHub Copilot or ChatGPT. Please include a summary of your prompts your submission.
3. Please don’t spend more than 2-4 hours working on this exercise.
4. Completion of this assignment is not required. Please focus on quality rather than finishing every task.
5. Utilize this repository for building the required components.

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

## Project Overview
You'll be working with a Rails 8 application that includes basic Account and Plan management with a signup flow. Your task is to build out the billing and subscription functionality to handle recurring revenue with usage-based overages.

## Requirements

### Subscription Creation and Management
When an account signs up for a plan, the system must create a subscription that tracks the relationship between the account and their chosen plan. Each subscription operates on a 30-day billing cycle regardless of whether the account has chosen monthly or yearly billing. The subscription must track the start date, current status (active, canceled, or paused), and billing frequency.

Every plan includes a base allocation of "widgets" that customers can consume during their billing period. The system must track widget usage against each subscription to determine when overages occur. Widget consumption should be trackable on a daily basis to support both monthly and yearly billing scenarios.

### Billing and Invoice Generation
The billing system operates differently based on the contract type. For monthly subscriptions, the system generates an invoice for the full plan price at the beginning of each 30-day term. At the end of the term, if the customer has consumed widgets beyond their plan allocation, a separate overage invoice is generated based on the excess usage and the plan's overage rate.

For yearly contracts, the system generates an invoice for the full annual amount (typically 12 months of the monthly rate with any applicable discount) at the beginning of the contract period. However, overage billing occurs monthly rather than annually. At the end of each 30-day period within the yearly contract, the system evaluates widget usage and generates overage invoices as needed.

All invoices must include essential details such as the billing period, line items with descriptions and amounts, issue date, due date, and current payment status. The system should support invoice statuses of unpaid, paid, and overdue.

### Payment Processing and Reconciliation
While the system does not need to integrate with actual payment gateways, it must provide mechanisms to record when invoices are paid. This includes updating invoice status, recording payment date and amount, and handling partial payments if applicable. The system should maintain a clear audit trail of all payment activities.

### Usage Tracking and Overage Calculation
For this exercise, assume widget usage tracking is handled by a separate service. Your billing system should consume usage totals and calculate overages by comparing actual usage against plan allocations.

For yearly contracts, overage calculations occur monthly while the base subscription remains active for the full year. You may simulate usage data through seed data, fixtures, or simple methods that return mock usage totals rather than building a complete tracking system.

### [BONUS] Revenue Reporting Dashboard
As a bonus feature, implement an internal dashboard that displays a monthly revenue waterfall. This dashboard should break down revenue by source (subscription fees vs. overage charges) and show month-over-month trends. The dashboard should aggregate data across all accounts and provide insights into recurring revenue patterns.

## What We Are Looking For
Here’s what we value in this assignment:
- Functionality as outlined above.
- Best practices and clean, maintainable code.
- If you make any assumptions, please document them in your README.
- Highlight any improvements you’d make with more time in your README. You’ll have the chance to discuss these during the live interview.

## Submission Guidelines
- Project Setup:
  - Set up your local development environment as needed.
  - Commit all changes to this repository.
- Submit Your Work:
  - Once your solution is complete and you’re ready to submit it, please create a Merge Request (Pull Request) against this repository.
  - Export AI prompt summaries and include them in the README file.
    - ChatGPT prompts can be exported to markdown (.md) format by clicking export in the top right corner of the chat window
    - Cursor prompts can be exported using https://github.com/thomas-pedersen/cursor-chat-browser
  - Email your submission to interview-submissions@omadahealth.com, cc'ing the recruiting team.
  - **Timeline: You have 3 days to complete and submit the assignment.** If you have questions or need assistance, contact interview-submissions@omadahealth.com.

## Setup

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

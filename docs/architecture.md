# System Architecture

## Overview

CodeDoctor AI follows a modular client-server architecture. The system is designed so that each component has a single responsibility and can evolve independently.

The application consists of:

* Frontend (Client)
* Backend (API Server)
* File Processing Engine
* Analysis Engine
* Report Generator

This separation makes the project easier to maintain, test, and scale.

---

# High-Level Architecture

```
                User
                  │
                  ▼
      React Frontend (Client)
                  │
          HTTP / REST API
                  │
                  ▼
        Express Backend (Server)
                  │
     ┌────────────┼────────────┐
     │            │            │
     ▼            ▼            ▼
 File Upload  ZIP Extractor  Project Parser
                              │
                              ▼
                      File Analysis Engine
                              │
                              ▼
                     Report Generator
                              │
                              ▼
                        JSON Response
                              │
                              ▼
                     React User Interface
```

---

# Client Responsibilities

The frontend is responsible for:

* Uploading ZIP files
* Displaying project structure
* Viewing source code
* Displaying analysis reports
* Downloading reports
* Managing user interactions

The frontend does not perform any code analysis.

---

# Server Responsibilities

The backend is responsible for:

* Receiving uploads
* Extracting archives
* Reading project files
* Building project metadata
* Running analysis
* Returning structured reports

---

# File Processing Pipeline

1. Receive ZIP file
2. Validate upload
3. Extract archive
4. Scan directories
5. Build project tree
6. Read supported source files
7. Pass files to analysis engine
8. Generate report
9. Return results

---

# Analysis Engine

The analysis engine is an independent module responsible for examining source code.

Future analysis types may include:

* Bug detection
* Code smells
* Security issues
* Performance warnings
* Duplicate code
* Complexity metrics

The engine should remain independent from the frontend.

---

# Report Generator

The report generator converts analysis results into structured output.

Possible formats:

* JSON
* Markdown
* PDF (future)

---

# Scalability

The architecture should support future features without major redesign.

Future modules may include:

* Authentication
* GitHub integration
* Background job queues
* Team workspaces
* Repository history
* AI-powered analysis providers

---

# Design Principles

The project follows these principles:

* Separation of concerns
* Modular design
* Single responsibility
* Clean architecture
* Extensibility
* Maintainability
* Testability

---

# Technology Stack (Initial)

Frontend:

* React
* Vite

Backend:

* Node.js
* Express

Utilities:

* Multer
* Adm-Zip

Version Control:

* Git

Future:

* Database
* Authentication
* Background workers
* AI providers

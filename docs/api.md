# API Documentation

## Overview

This document defines the REST API endpoints for the CodeDoctor AI MVP.

The frontend communicates with the backend using JSON over HTTP.

Base URL (Development):

```
http://localhost:5000/api
```

---

# Health Check

## GET /health

### Description

Checks whether the backend server is running.

### Response

```json
{
  "success": true,
  "message": "Server is running."
}
```

---

# Upload Project

## POST /upload

### Description

Uploads a ZIP file containing a source code project.

### Request

Content-Type:

```
multipart/form-data
```

Field:

```
project
```

### Success Response

```json
{
  "success": true,
  "projectId": "abc123",
  "message": "Project uploaded successfully."
}
```

---

# Project Tree

## GET /projects/:projectId/tree

### Description

Returns the folder and file hierarchy of an uploaded project.

### Success Response

```json
{
  "success": true,
  "tree": []
}
```

---

# File Content

## GET /projects/:projectId/file

### Query Parameters

```
path
```

Example:

```
/projects/abc123/file?path=src/App.jsx
```

### Success Response

```json
{
  "success": true,
  "content": "..."
}
```

---

# Analyze File

## POST /analyze/file

### Description

Analyzes a single source file.

### Request

```json
{
  "projectId": "abc123",
  "path": "src/App.jsx"
}
```

### Success Response

```json
{
  "success": true,
  "issues": [],
  "summary": {}
}
```

---

# Analyze Project

## POST /analyze/project

### Description

Runs analysis on the entire uploaded project.

### Request

```json
{
  "projectId": "abc123"
}
```

### Success Response

```json
{
  "success": true,
  "summary": {},
  "issues": []
}
```

---

# Download Report

## GET /reports/:projectId

### Description

Downloads the generated analysis report.

### Response

Report file (future implementation)

---

# Response Format

Every API should follow this standard format.

### Success

```json
{
  "success": true,
  "data": {}
}
```

### Error

```json
{
  "success": false,
  "message": "Error description"
}
```

---

# Future APIs

The following endpoints are planned for future releases:

* User Authentication
* GitHub Repository Import
* Project History
* Team Collaboration
* AI Chat with Repository
* Billing & Subscription
* Notifications
* Settings

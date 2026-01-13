# dotnet-mcp-playground

A .NET 10 playground project demonstrating the integration of **Model Context Protocol (MCP)** with ASP.NET Core Minimal
APIs. This project showcases a Todo API that can be used both as a traditional REST API and as an MCP server for AI
assistants like Claude Desktop.

## 🚀 Features

- **ASP.NET Core Minimal APIs** - Lightweight and high-performance REST endpoints
- **MCP Server Integration** - Exposes Todo operations as MCP tools for AI assistants
- **Native AOT Support** - Configured for Ahead-of-Time compilation for faster startup
- **OpenAPI** - API documentation with Scalar UI
- **In-Memory Storage** - Simple in-memory data store for todos
- **.NET 10** - Using the latest .NET features

## 📋 Prerequisites

- [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0) (version 10.0.101 or later)
- PowerShell 7.0+ (for running the SSE server script)

## 🏗️ Project Structure

```
dotnet-mcp-playground/
├── Directory.Build.props       # Common MSBuild properties
├── Directory.Packages.props    # Central package version management
├── global.json                 # SDK version configuration
├── start-sse-server.ps1        # Script to start MCP SSE server
├── _httpclients/               # HTTP client files for testing
│   ├── http-client.env.json    # Environment configuration
│   ├── todos.http              # Todo API requests
│   ├── mcp.http                # MCP endpoint requests
│   └── openapi.http            # OpenAPI documentation requests
├── src/
│   └── TodoApi/
│       ├── Program.cs                      # Application entry point
│       ├── TodoMcpTools.cs                 # MCP tool definitions
│       ├── AppJsonSerializerContext.cs     # JSON serialization for AOT
│       ├── Abstractions/
│       │   └── IEndpoint.cs                # Endpoint interface
│       ├── Endpoints/
│       │   └── TodoEndpoints.cs            # REST API endpoints
│       ├── Extensions/
│       │   └── EndpointExtensions.cs       # DI extensions
│       ├── Models/
│       │   ├── Todo.cs                     # Todo record
│       │   └── TodoResult.cs               # Operation result wrapper
│       ├── Storage/
│       │   └── InMemoryTodoStore.cs        # In-memory data store
│       └── Properties/
│           └── launchSettings.json         # Development settings
```

## 🔧 Getting Started

### Clone and Run

```bash
# Clone the repository
git clone https://github.com/your-username/dotnet-mcp-playground.git
cd dotnet-mcp-playground

# Restore dependencies
dotnet restore

# Run the application
dotnet run --project src/TodoApi
```

The API will be available at `http://localhost:5103`

### Access the API

- **API Endpoints**: `http://localhost:5103/api/todos`
- **OpenAPI Documentation**: `http://localhost:5103/scalar`
- **MCP Endpoint**: `http://localhost:5103/mcp`

## 📖 API Endpoints

| Method | Endpoint                     | Description                                        |
|--------|------------------------------|----------------------------------------------------|
| GET    | `/api/todos`                 | Get all todos (optional: `?isComplete=true/false`) |
| POST   | `/api/todos`                 | Add a new todo                                     |
| PATCH  | `/api/todos/{id}/complete`   | Mark a todo as complete                            |
| PATCH  | `/api/todos/{id}/incomplete` | Mark a todo as incomplete                          |

## 🤖 MCP Tools

This project exposes the following MCP tools for AI assistants:

| Tool                 | Description                                                    |
|----------------------|----------------------------------------------------------------|
| `GetTodos`           | Get todos from the list with optional completion status filter |
| `AddTodo`            | Add a single todo item                                         |
| `AddMultipleTodos`   | Add multiple todos at once from a JSON array                   |
| `MarkTodoComplete`   | Mark a todo as complete by ID                                  |
| `MarkTodoIncomplete` | Mark a todo as incomplete by ID                                |

## 🔌 Claude Desktop Integration

To use this MCP server with Claude Desktop:

### 1. Start the SSE Server

```powershell
# Using the provided script (runs on port 5555)
./start-sse-server.ps1
```

Or manually:

```bash
dotnet run --project src/TodoApi
```

### 2. Configure Claude Desktop

Add the following to your Claude Desktop configuration file:

**Windows**: `%APPDATA%\Claude\claude_desktop_config.json`
**macOS**: `~/Library/Application Support/Claude/claude_desktop_config.json`

```json
{
  "mcpServers": {
    "todo-api": {
      "url": "http://localhost:5103/mcp"
    }
  }
}
```

### 3. Restart Claude Desktop

After configuring, restart Claude Desktop to connect to the MCP server.

## 📦 Dependencies

| Package                                                                                     | Version         | Description                 |
|---------------------------------------------------------------------------------------------|-----------------|-----------------------------|
| [ModelContextProtocol](https://github.com/modelcontextprotocol/csharp-sdk)                  | 0.5.0-preview.1 | MCP .NET SDK                |
| [ModelContextProtocol.AspNetCore](https://github.com/modelcontextprotocol/csharp-sdk)       | 0.5.0-preview.1 | ASP.NET Core integration    |
| [Microsoft.AspNetCore.OpenApi](https://www.nuget.org/packages/Microsoft.AspNetCore.OpenApi) | 10.0.1          | OpenAPI support             |
| [Scalar.AspNetCore](https://github.com/scalar/scalar)                                       | 2.12.5          | Scalar API documentation UI |

## 🧪 Testing with HTTP Files

The project includes HTTP client files in the `_httpclients/` folder for testing the API:

### Environment Configuration (`http-client.env.json`)

```json
{
  "dev": {
    "host": "http://localhost:5103"
  },
  "sse": {
    "host": "http://localhost:5555"
  }
}
```

### Available HTTP Files

| File           | Description                          |
|----------------|--------------------------------------|
| `todos.http`   | Todo API CRUD operations             |
| `mcp.http`     | MCP protocol requests (JSON-RPC 2.0) |
| `openapi.http` | OpenAPI documentation endpoints      |

### Example: Todo API Requests (`todos.http`)

```http
### Get all todos
GET {{baseUrl}}/api/todos
Accept: application/json

### Add a new todo
POST {{baseUrl}}/api/todos
Content-Type: application/json

{
  "id": 0,
  "title": "Buy groceries",
  "isComplete": false
}

### Mark todo as complete
PATCH {{baseUrl}}/api/todos/1/complete
Accept: application/json
```

### Example: MCP Tool Calls (`mcp.http`)

```http
### MCP Call Tool - AddTodo
POST {{baseUrl}}/mcp
Content-Type: application/json

{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "tools/call",
  "params": {
    "name": "AddTodo",
    "arguments": {
      "title": "Learn MCP Protocol"
    }
  }
}
```

### How to Use

1. Open any `.http` file in the `_httpclients/` folder
2. Select environment (`dev` or `sse`) in your IDE
3. Click the run button next to any request

Supported IDEs:

- **JetBrains Rider**: Built-in HTTP client
- **Visual Studio**: HTTP File Editor
- **VS Code**: REST Client extension

## 🛠️ Development

### Build

```bash
dotnet build
```

### Run in Development Mode

```bash
dotnet run --project src/TodoApi --environment Development
```

### Publish with Native AOT

```bash
dotnet publish src/TodoApi -c Release
```

## 📝 Example Usage

### Adding a Todo via MCP

When connected to Claude Desktop, you can ask:

> "Add a todo to buy milk"

Claude will use the `AddTodo` MCP tool to create the todo.

### Getting Todos via MCP

> "Show me all my incomplete todos"

Claude will use the `GetTodos` MCP tool with `isComplete=false` filter.
---

Built with ❤️ using .NET 10 and Model Context Protocol


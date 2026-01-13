using Scalar.AspNetCore;
using TodoApi;
using TodoApi.Extensions;

var builder = WebApplication.CreateSlimBuilder(args);

builder.Services.ConfigureHttpJsonOptions(options =>
{
    options.SerializerOptions.TypeInfoResolverChain.Insert(0, AppJsonSerializerContext.Default);
});

builder.Services.AddEndpoints();

// Add MCP server with HTTP transport (for SSE)
builder.Services
       .AddMcpServer()
       .WithHttpTransport()
       .WithTools<TodoMcpTools>();

builder.Services.AddOpenApi();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
    app.MapScalarApiReference();
}

app.MapMcp("/mcp");

app.MapEndpoints();

await app.RunAsync();

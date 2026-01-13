using TodoApi.Abstractions;
using TodoApi.Models;
using TodoApi.Storage;

namespace TodoApi.Endpoints;

internal sealed class TodoEndpoints : IEndpoint
{
    public void MapEndpoint(IEndpointRouteBuilder app)
    {
        var api = app.MapGroup("/api");
        api.MapGet("/todos", GetTodosHandler);
        api.MapPost("/todos", AddTodoHandler);
        api.MapPatch("/todos/{id:int}/complete", MarkTodoCompleteHandler);
        api.MapPatch("/todos/{id:int}/incomplete", MarkTodoIncompleteHandler);
    }

    private static IResult GetTodosHandler(bool? isComplete)
    {
        var todos = TodoStore.GetAll(isComplete);

        return Results.Ok(todos);
    }

    private static IResult AddTodoHandler(Todo todo)
    {
        var added = TodoStore.Add(todo);

        return Results.Created($"/todos/{added.Id}", added);
    }

    private static IResult MarkTodoCompleteHandler(int id)
    {
        var updated = TodoStore.MarkComplete(id);

        return updated is null ? Results.NotFound() : Results.Ok(updated);
    }

    private static IResult MarkTodoIncompleteHandler(int id)
    {
        var updated = TodoStore.MarkIncomplete(id);

        return updated is null ? Results.NotFound() : Results.Ok(updated);
    }
}

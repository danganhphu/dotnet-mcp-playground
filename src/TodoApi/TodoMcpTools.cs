using System.ComponentModel;
using System.Text.Json;
using ModelContextProtocol.Server;
using TodoApi.Storage;

namespace TodoApi;

public sealed class TodoMcpTools
{
    [McpServerTool, Description("Get todos from the todo list. Can optionally filter by completion status.")]
    public static string GetTodos([Description(
                                      "Filter by completion status: true for completed items, false for incomplete items, or omit to get all items")]
                                  bool? isComplete = null)
    {
        var todos = TodoStore.GetAll(isComplete);

        return JsonSerializer.Serialize(
            todos,
            AppJsonSerializerContext.Default.IEnumerableTodo);
    }

    [McpServerTool, Description("Add a single todo to the todo list.")]
    public static string AddTodo([Description("The title of the todo to add")] string title)
    {
        var added = TodoStore.Add(title);

        return JsonSerializer.Serialize(
            added,
            AppJsonSerializerContext.Default.Todo);
    }

    [McpServerTool,
     Description(
         "Add multiple todos at once. Use this when the user wants to add several items. Provide a JSON array of title strings.")]
    public static string AddMultipleTodos(
        [Description("JSON array of todo titles, e.g. [\"Buy milk\", \"Walk dog\", \"Send email\"]")] string titlesJson)
    {
        var titles = JsonSerializer.Deserialize(titlesJson, AppJsonSerializerContext.Default.StringArray) ?? [];

        var addedTodos = titles
                         .Select(TodoStore.Add)
                         .ToList();

        return JsonSerializer.Serialize(
            addedTodos,
            AppJsonSerializerContext.Default.ListTodo);
    }

    [McpServerTool, Description("Mark a todo item as complete.")]
    public static string MarkTodoComplete([Description("The ID of the todo to mark as complete")] int id)
    {
        var updated = TodoStore.MarkComplete(id);

        return updated is null
                   ? JsonSerializer.Serialize(
                       new(false, null, $"Todo with ID {id} not found"),
                       AppJsonSerializerContext.Default.TodoResult)
                   : JsonSerializer.Serialize(
                       new(true, updated, null),
                       AppJsonSerializerContext.Default.TodoResult);
    }

    [McpServerTool, Description("Mark a todo item as incomplete (not done).")]
    public static string MarkTodoIncomplete([Description("The ID of the todo to mark as incomplete")] int id)
    {
        var updated = TodoStore.MarkIncomplete(id);

        return updated is null
                   ? JsonSerializer.Serialize(
                       new(false, null, $"Todo with ID {id} not found"),
                       AppJsonSerializerContext.Default.TodoResult)
                   : JsonSerializer.Serialize(
                       new(true, updated, null),
                       AppJsonSerializerContext.Default.TodoResult);
    }
}

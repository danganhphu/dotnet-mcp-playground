using TodoApi.Models;

namespace TodoApi.Storage;

internal static class TodoStore
{
    private static readonly List<Todo> _todos = [];
    private static int _nextId;

    public static IEnumerable<Todo> GetAll(bool? isComplete = null)
        => isComplete is null ? _todos : _todos.Where(t => t.IsComplete == isComplete.Value);

    public static Todo Add(string title)
    {
        var id = Interlocked.Increment(ref _nextId);
        var todo = new Todo(id, title, false);
        _todos.Add(todo);

        return todo;
    }

    public static Todo Add(Todo todo)
    {
        var id = Interlocked.Increment(ref _nextId);
        var t = todo with { Id = id };
        _todos.Add(t);

        return t;
    }

    public static Todo? MarkComplete(int id)
    {
        var todo = _todos.FirstOrDefault(t => t.Id == id);

        if (todo is null)
        {
            return null;
        }

        var updated = todo with { IsComplete = true };
        var index = _todos.IndexOf(todo);
        _todos[index] = updated;

        return updated;
    }

    public static Todo? MarkIncomplete(int id)
    {
        var todo = _todos.FirstOrDefault(t => t.Id == id);

        if (todo is null)
        {
            return null;
        }

        var updated = todo with { IsComplete = false };
        var index = _todos.IndexOf(todo);
        _todos[index] = updated;

        return updated;
    }
}

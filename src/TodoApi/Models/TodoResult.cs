namespace TodoApi.Models;

public sealed record TodoResult(bool Success, Todo? Todo, string? Error);

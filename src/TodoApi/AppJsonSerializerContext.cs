using System.Text.Json.Serialization;
using TodoApi.Models;

namespace TodoApi;

[JsonSerializable(typeof(Todo)), JsonSerializable(typeof(List<Todo>)), JsonSerializable(typeof(IEnumerable<Todo>)),
 JsonSerializable(typeof(string[])), JsonSerializable(typeof(TodoResult)), JsonSerializable(typeof(bool)),
 JsonSerializable(typeof(bool?))]
internal partial class AppJsonSerializerContext : JsonSerializerContext;

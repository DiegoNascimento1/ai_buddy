/// Fonte de tempo injetável: permite testar regras que dependem do relógio
/// (dica do dia, diário, "há 5 min") de forma determinística.
abstract interface class Clock {
  DateTime now();
}

/// Relógio real do sistema (hora local).
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

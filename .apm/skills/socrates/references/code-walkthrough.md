# Code walkthrough: understanding code an agent wrote

The goal is that the user can follow and change the code, not that they have read every line.

## Route

- Take one user action end to end (input → data → screen, or request → storage → response), not file by file and not
  function by function.
- Before the first question, show the route as a short numbered list of stops with `file:line`. It is a map, a fact,
  not a conclusion. Let the module boundaries show: what each stop imports, and so what would move with it if the code
  were split.

## At each stop

- Quote the few lines and ask one question: where a value comes from, where it goes, or what breaks if a line changes.
- The user can say „dalej” for a pattern they already know; move on without checking.
- Prefer a prediction that can be checked: the user says what will happen, then a test or a small temporary change
  shows it. Afterwards undo exactly that change by hand, never by discarding the file's uncommitted work.
- Agent-written code is not a model answer. After the user has answered, say plainly when a stop is wrong or more
  complex than needed. A design reason found neither in the code nor in the records is a guess: call it one.

## Parts and close

- A part is at most five stops and follows the session limits; a longer route is several parts.
- Close: the user retells the flow without looking at the code. Then name in one line what the route did not cover
  (error paths, other actions), so one path is not taken for the whole.

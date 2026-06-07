# Escape Vector Rules Spec

## Board

- The board is 9x9.
- Coordinates use `Vector2i(x, y)`, with `x` and `y` from `0` through `8`.
- Jump gates are the four corners: `(0,0)`, `(8,0)`, `(0,8)`, `(8,8)`.
- The starting center is `(4,4)`.

## Sides And Pieces

- `Side.ESCAPE`: AI Core plus Escorts.
- `Side.BLOCKADE`: Drones.
- `PieceType.CORE`: the only piece that wins by reaching a corner.
- `PieceType.ESCORT`: normal Escape piece.
- `PieceType.DRONE`: normal Blockade piece.

## Default Setup

Escape:

- Core: `(4,4)`
- Escorts: `(4,3)`, `(4,5)`, `(3,4)`, `(5,4)`, `(3,3)`, `(3,5)`, `(5,3)`, `(5,5)`

Blockade:

- Top: `(3,0)`, `(4,0)`, `(5,0)`, `(4,1)`
- Bottom: `(3,8)`, `(4,8)`, `(5,8)`, `(4,7)`
- Left: `(0,3)`, `(0,4)`, `(0,5)`, `(1,4)`
- Right: `(8,3)`, `(8,4)`, `(8,5)`, `(7,4)`

## Movement

- All pieces move orthogonally any number of empty spaces, like a chess rook.
- Pieces may not jump over other pieces.
- Only the AI Core may enter a jump gate corner.
- Other pieces may not enter jump gate corners.
- A piece may only move to an empty cell.

## Capturing Normal Pieces

After each move, captures are checked in all four orthogonal directions:

- An opposing non-Core piece is captured when it stands directly next to the moved piece and another own piece stands directly beyond it.
- This creates an own piece - opposing piece - own piece sandwich.
- A moved non-Core piece is captured when it ends the move directly between two opposing pieces on the same row or column.
- The AI Core is not part of normal sandwich captures: it cannot be captured this way, perform this capture, anchor this capture, or count as a hostile sandwich side.
- Captured pieces are removed after the move.
- A move may capture multiple pieces.

## Capturing The AI Core

- The AI Core is captured when all four orthogonal neighbor cells are either occupied by Blockade Drones or blocked by the board edge.
- The AI Core must also have zero legal moves.

## Win Conditions

- Escape wins immediately when the AI Core reaches any corner.
- Blockade wins immediately when the AI Core is captured.
- If the next active side has no legal moves after a move, that side loses immediately and the opposing side wins.

## Close Battle Anti-Repeat

- Close Battle is enabled by default.
- Close Battle starts once `move_history` contains 100 half-moves.
- During Close Battle, a piece may not exactly repeat or directly reverse either of its last two own moves.
- Close Battle filtering applies to all sides and to human and AI moves.
- If Close Battle filtering leaves the active side with no legal moves, the normal no-legal-moves loss rule applies.
- Draw remains available as a game status, but repeated-move loops are resolved through Close Battle rather than automatic draw.

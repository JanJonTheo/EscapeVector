class_name EVEnums
extends RefCounted

enum Side {
	ESCAPE,
	BLOCKADE,
}

enum PieceType {
	CORE,
	ESCORT,
	DRONE,
}

enum GameStatus {
	RUNNING,
	ESCAPE_WIN,
	BLOCKADE_WIN,
	DRAW,
}

static func other_side(side: int) -> int:
	if side == Side.ESCAPE:
		return Side.BLOCKADE
	return Side.ESCAPE


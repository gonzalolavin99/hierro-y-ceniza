class_name Endings
extends RefCounted
## Los dos finales (docs/11_GUION.md §6 y §7). Seis cosas discretas, repartidas por los cuatro actos; con cuatro, Kael puede
## bajar la espada ante Aren. El juego no lo dice nunca: ni que existen, ni cuáles son, ni cuántas lleva.

const KINDNESSES: Array[StringName] = [
	StoryMarks.DESERTER_SPARED, StoryMarks.LAZARET_KEY_LEFT, StoryMarks.ILSE_LISTENED,
	StoryMarks.ORME_LETTER, StoryMarks.DOV_TRUTH, StoryMarks.CAPITAL_REGISTER,
]
const NEEDED: int = 4


static func count() -> int:
	return KINDNESSES.filter(func(mark: StringName) -> bool: return Story.heard(mark)).size()


## ¿Puede Kael bajar la espada ante Aren?
static func can_lower_sword() -> bool:
	return count() >= NEEDED


## ¿Lleva algo que enseñar (la carta del Regente o el registro)? Si no, solo tiene su palabra.
static func has_proof() -> bool:
	return Story.heard(StoryMarks.ORME_LETTER) or Story.heard(StoryMarks.CAPITAL_REGISTER)

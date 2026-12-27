class_name PotionData
extends ItemData
## PotionData - ein Trank (Z2): Man trägt ihn im Inventar und trinkt ihn mit Q.
##
## Erweitert ItemData; trinken lässt ihn der Baustein PotionBelt der Figur. Wie viele man
## höchstens dabeihat, steht in carry_limit. Beispiel: data/items/healing_potion.tres.

## So viel Leben gibt er zurück. Ein Herz sind 20.
@export var heal := 40.0
## Was er tut, für die Fenster, etwa "heilt zwei Herzen". Passt zu heal.
@export var effect_text := ""

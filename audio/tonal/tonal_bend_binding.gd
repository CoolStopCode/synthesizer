class_name TonalBendBinding
extends Resource

@export var bend_binding : Dictionary[int, TonalBendBehavior]

func build_chord(scale : TonalScale, index : int, bend : int):
	return bend_binding[bend].build_chord(scale, index)

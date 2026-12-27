extends ParallaxLayer

# Moving background layer: scrolls on its own (clouds, birds, fog, tumbleweeds...)
# and can spin its children. motion_mirroring must be set so the layer loops seamlessly.

@export var drift_speed : float = 20.0 # px/sec to the left
@export var spin_speed : float = 0.0   # rad/sec rotation of every child sprite

func _process(delta):
	motion_offset.x -= drift_speed * delta
	if spin_speed != 0.0:
		for child in get_children():
			child.rotation += spin_speed * delta

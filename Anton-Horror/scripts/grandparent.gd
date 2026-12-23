extends CharacterBody3D

const GRANNY_MODEL := "res://models/characters/granny/Granny.glb"
const GRANDPA_MODEL := "res://models/characters/grandpa/Village_Character_Grandpa.fbx"
const GRANDPA_COLOR := "res://models/characters/grandpa/Village_Character_Grandpa_color.webp"
const GRANDPA_NORMAL := "res://models/characters/grandpa/Village_Character_Grandpa_normal.webp"
const GRANDPA_ROUGHNESS := "res://models/characters/grandpa/Village_Character_Grandpa_roughness.webp"
const GRANDPA_METALLIC := "res://models/characters/grandpa/Village_Character_Grandpa_metallic.webp"

var anger := 0.0
var target: Node3D
var home := Vector3.ZERO
var wander := Vector3.ZERO
var wait := 2.0
var walk_time := 0.0
var visual_root: Node3D
var animation_player: AnimationPlayer
var model_loaded := false
var is_granny := false

# Kept only as a temporary compatibility fallback while the supplied binary assets
# are transferred into the repository. When the exact model files exist, this path
# is never built or displayed.
var fallback_left_leg: Node3D
var fallback_right_leg: Node3D
var fallback_left_arm: Node3D
var fallback_right_arm: Node3D

func _ready() -> void:
 home = global_position
 is_granny = name == "Бабушка"
 _create_collision()
 _load_character_model()
 if not model_loaded:
  _build_fallback_character()
 _wander()

func _create_collision() -> void:
 var collision := CollisionShape3D.new()
 collision.name = "CharacterCollision"
 var capsule := CapsuleShape3D.new()
 capsule.radius = 0.34
 capsule.height = 1.72
 collision.shape = capsule
 add_child(collision)

func _load_character_model() -> void:
 var model_path := GRANNY_MODEL if is_granny else GRANDPA_MODEL
 if not ResourceLoader.exists(model_path):
  push_warning("Character model is not in the project yet: " + model_path)
  return
 var packed := load(model_path) as PackedScene
 if packed == null:
  push_error("Could not import character model: " + model_path)
  return
 visual_root = Node3D.new()
 visual_root.name = "CharacterVisual"
 add_child(visual_root)
 var model := packed.instantiate()
 model.name = "ImportedCharacter"
 visual_root.add_child(model)
 # The supplied Granny GLB is a small, fully rigged mesh. Grandpa's FBX is
 # authored at approximately human scale, so the two use separate scale factors.
 model.rotation_degrees.y = 180.0
 if not is_granny:
  _apply_grandpa_textures(model)
 _fit_model_to_capsule(model, 1.78 if is_granny else 1.88)
 _find_animation_player(model)
 if animation_player:
  var names := animation_player.get_animation_list()
  if not names.is_empty():
   animation_player.play(names[0])
   animation_player.speed_scale = 1.0
 model_loaded = true

func _fit_model_to_capsule(model: Node3D, target_height: float) -> void:
 var inverse := model.global_transform.affine_inverse()
 var bounds := AABB()
 var found := false
 var stack: Array[Node] = [model]
 while not stack.is_empty():
  var node: Node = stack.pop_back()
  if node is MeshInstance3D:
   var mesh_node := node as MeshInstance3D
   if mesh_node.mesh:
    var local_box := mesh_node.get_aabb()
    var to_model := inverse * mesh_node.global_transform
    for ix in [0,1]:
     for iy in [0,1]:
      for iz in [0,1]:
       var corner := local_box.position + Vector3(local_box.size.x*ix,local_box.size.y*iy,local_box.size.z*iz)
       var point := to_model * corner
       if not found:
        bounds = AABB(point,Vector3.ZERO)
        found = true
       else:
        bounds = bounds.expand(point)
  for child in node.get_children():
   stack.append(child)
 if not found or bounds.size.y <= 0.001:
  model.scale = Vector3.ONE
  return
 var uniform_scale := target_height / bounds.size.y
 model.scale = Vector3.ONE * uniform_scale
 model.position.y -= bounds.position.y * uniform_scale
 # Keep the imported model centred over its collision capsule.
 model.position.x -= (bounds.position.x + bounds.size.x*0.5) * uniform_scale
 model.position.z -= (bounds.position.z + bounds.size.z*0.5) * uniform_scale

func _apply_grandpa_textures(root: Node) -> void:
 var color_tex := load(GRANDPA_COLOR) as Texture2D if ResourceLoader.exists(GRANDPA_COLOR) else null
 var normal_tex := load(GRANDPA_NORMAL) as Texture2D if ResourceLoader.exists(GRANDPA_NORMAL) else null
 var rough_tex := load(GRANDPA_ROUGHNESS) as Texture2D if ResourceLoader.exists(GRANDPA_ROUGHNESS) else null
 var metal_tex := load(GRANDPA_METALLIC) as Texture2D if ResourceLoader.exists(GRANDPA_METALLIC) else null
 var material := StandardMaterial3D.new()
 if color_tex:
  material.albedo_texture = color_tex
  material.albedo_color = Color.WHITE
 material.roughness = 0.82
 if rough_tex:
  material.roughness_texture = rough_tex
 if normal_tex:
  material.normal_enabled = true
  material.normal_texture = normal_tex
 if metal_tex:
  material.metallic_texture = metal_tex
  material.metallic = 0.12
 _apply_material_recursive(root, material)

func _apply_material_recursive(node: Node, material: Material) -> void:
 if node is MeshInstance3D:
  var mesh_instance := node as MeshInstance3D
  if mesh_instance.mesh:
   for surface in range(mesh_instance.mesh.get_surface_count()):
    mesh_instance.set_surface_override_material(surface, material)
 for child in node.get_children():
  _apply_material_recursive(child, material)

func _find_animation_player(root: Node) -> void:
 if root is AnimationPlayer and animation_player == null:
  animation_player = root as AnimationPlayer
 for child in root.get_children():
  _find_animation_player(child)

func _build_fallback_character() -> void:
 visual_root = Node3D.new()
 visual_root.name = "TemporaryFallbackCharacter"
 add_child(visual_root)
 var torso := MeshInstance3D.new()
 var torso_mesh := CapsuleMesh.new()
 torso_mesh.radius = 0.36
 torso_mesh.height = 1.12
 torso.mesh = torso_mesh
 torso.position.y = 0.72
 var cloth := StandardMaterial3D.new()
 cloth.albedo_color = Color(0.34,0.22,0.20) if is_granny else Color(0.19,0.25,0.31)
 cloth.roughness = 0.96
 torso.material_override = cloth
 visual_root.add_child(torso)
 var head := MeshInstance3D.new()
 var head_mesh := SphereMesh.new()
 head_mesh.radius = 0.25
 head_mesh.height = 0.5
 head.mesh = head_mesh
 head.position.y = 1.48
 var skin := StandardMaterial3D.new()
 skin.albedo_color = Color(0.72,0.57,0.48)
 head.material_override = skin
 visual_root.add_child(head)
 var hair := MeshInstance3D.new()
 var hair_mesh := SphereMesh.new()
 hair_mesh.radius = 0.265
 hair_mesh.height = 0.24
 hair.mesh = hair_mesh
 hair.position = Vector3(0,1.63,0)
 var hair_material := StandardMaterial3D.new()
 hair_material.albedo_color = Color(0.72,0.70,0.64) if is_granny else Color(0.48,0.45,0.40)
 hair.material_override = hair_material
 visual_root.add_child(hair)
 for side in [-1,1]:
  var eye := MeshInstance3D.new()
  var eye_mesh := SphereMesh.new()
  eye_mesh.radius = 0.035
  eye_mesh.height = 0.07
  eye.mesh = eye_mesh
  eye.position = Vector3(side*0.09,1.49,-0.215)
  var eye_material := StandardMaterial3D.new()
  eye_material.albedo_color = Color(0.08,0.06,0.05)
  eye.material_override = eye_material
  visual_root.add_child(eye)
 fallback_left_arm = _make_fallback_limb(Vector3(-0.43,0.95,0),Color(0.42,0.30,0.25))
 fallback_right_arm = _make_fallback_limb(Vector3(0.43,0.95,0),Color(0.42,0.30,0.25))
 fallback_left_leg = _make_fallback_limb(Vector3(-0.17,0.28,0),Color(0.15,0.14,0.14))
 fallback_right_leg = _make_fallback_limb(Vector3(0.17,0.28,0),Color(0.15,0.14,0.14))

func _make_fallback_limb(position: Vector3, color: Color) -> Node3D:
 var pivot := Node3D.new()
 pivot.position = position
 visual_root.add_child(pivot)
 var mesh := MeshInstance3D.new()
 var capsule := CapsuleMesh.new()
 capsule.radius = 0.115
 capsule.height = 0.72
 mesh.mesh = capsule
 mesh.position.y = -0.25
 var material := StandardMaterial3D.new()
 material.albedo_color = color
 mesh.material_override = material
 pivot.add_child(mesh)
 return pivot

func _wander() -> void:
 wander = home + Vector3(randf_range(-2.5,2.5),0,randf_range(-2.5,2.5))
 wait = randf_range(2,4)

func _physics_process(delta: float) -> void:
 var chasing := target != null and is_instance_valid(target) and anger >= 25.0 and not target.get("hidden")
 var destination: Vector3 = target.global_position if chasing else wander
 var direction := destination - global_position
 direction.y = 0.0
 var moving := direction.length() > 0.45
 var speed := 2.9 if chasing else 0.9
 if moving:
  direction = direction.normalized()
  velocity.x = direction.x * speed
  velocity.z = direction.z * speed
  look_at(Vector3(destination.x,global_position.y,destination.z),Vector3.UP)
  walk_time += delta * (10.0 if chasing else 5.0)
 else:
  velocity.x = move_toward(velocity.x,0.0,5.0*delta)
  velocity.z = move_toward(velocity.z,0.0,5.0*delta)
  if not chasing:
   wait -= delta
   if wait <= 0.0:
    _wander()
 if model_loaded and animation_player:
  animation_player.speed_scale = 1.42 if chasing else (1.0 if moving else 0.78)
 if not model_loaded:
  _animate_fallback(moving,delta)
 if not is_on_floor():
  velocity.y -= 18.0 * delta
 else:
  velocity.y = 0.0
 move_and_slide()

func _animate_fallback(moving: bool, delta: float) -> void:
 if fallback_left_leg == null:
  return
 var stride := sin(walk_time) * 0.45 if moving else 0.0
 fallback_left_leg.rotation.x = move_toward(fallback_left_leg.rotation.x,stride,delta*5.0)
 fallback_right_leg.rotation.x = move_toward(fallback_right_leg.rotation.x,-stride,delta*5.0)
 fallback_left_arm.rotation.x = move_toward(fallback_left_arm.rotation.x,-stride*0.75,delta*5.0)
 fallback_right_arm.rotation.x = move_toward(fallback_right_arm.rotation.x,stride*0.75,delta*5.0)

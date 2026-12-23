extends CharacterBody3D
var anger=0.0
var target
var home=Vector3.ZERO
var wander=Vector3.ZERO
var wait=2.0
var walk_time=0.0
var body:MeshInstance3D
var left_leg:Node3D
var right_leg:Node3D
var left_arm:Node3D
var right_arm:Node3D
var model_animation:AnimationPlayer
var model_instance:Node3D
func _ready():
 home=global_position
 var c=CollisionShape3D.new()
 var s=CapsuleShape3D.new()
 s.radius=0.34
 s.height=1.72
 c.shape=s
 add_child(c)
 var model_path="res://models/characters/grandma.glb" if name=="Бабушка" else "res://models/characters/grandpa.glb"
 if ResourceLoader.exists(model_path):
  var packed=load(model_path) as PackedScene
  if packed:
   model_instance=packed.instantiate()
   model_instance.name="CharacterModel"
   add_child(model_instance)
   model_instance.position.y=-0.88
   model_animation=_find_animation_player(model_instance)
   _play_model_animation("Idle")
   _wander()
   return
 body=MeshInstance3D.new()
 var torso=CapsuleMesh.new()
 torso.radius=0.36
 torso.height=1.12
 body.mesh=torso
 body.position.y=0.72
 var cloth=StandardMaterial3D.new()
 cloth.albedo_color=Color(0.34,0.22,0.20) if name=="Бабушка" else Color(0.19,0.25,0.31)
 cloth.roughness=0.96
 body.material_override=cloth
 add_child(body)
 var head=MeshInstance3D.new()
 var hs=SphereMesh.new()
 hs.radius=0.25
 hs.height=0.5
 head.mesh=hs
 head.position.y=1.48
 var skin=StandardMaterial3D.new()
 skin.albedo_color=Color(0.72,0.57,0.48)
 head.material_override=skin
 add_child(head)
 var hair=MeshInstance3D.new()
 var hm=SphereMesh.new()
 hm.radius=0.265
 hm.height=0.24
 hair.mesh=hm
 hair.position=Vector3(0,1.63,0)
 var hairmat=StandardMaterial3D.new()
 hairmat.albedo_color=Color(0.72,0.70,0.64) if name=="Бабушка" else Color(0.48,0.45,0.40)
 hair.material_override=hairmat
 add_child(hair)
 for side in [-1,1]:
  var eye=MeshInstance3D.new()
  var em=SphereMesh.new()
  em.radius=0.035
  em.height=0.07
  eye.mesh=em
  eye.position=Vector3(side*0.09,1.49,-0.215)
  var eyemat=StandardMaterial3D.new()
  eyemat.albedo_color=Color(0.08,0.06,0.05)
  eye.material_override=eyemat
  add_child(eye)
 left_arm=_limb(Vector3(-0.43,0.95,0),Color(0.42,0.30,0.25))
 right_arm=_limb(Vector3(0.43,0.95,0),Color(0.42,0.30,0.25))
 left_leg=_limb(Vector3(-0.17,0.28,0),Color(0.15,0.14,0.14))
 right_leg=_limb(Vector3(0.17,0.28,0),Color(0.15,0.14,0.14))
 _wander()
func _limb(p,col):
 var pivot=Node3D.new()
 pivot.position=p
 add_child(pivot)
 var mesh=MeshInstance3D.new()
 var capsule=CapsuleMesh.new()
 capsule.radius=0.115
 capsule.height=0.72
 mesh.mesh=capsule
 mesh.position.y=-0.25
 var mat=StandardMaterial3D.new()
 mat.albedo_color=col
 mesh.material_override=mat
 pivot.add_child(mesh)
 return pivot
func _find_animation_player(root:Node) -> AnimationPlayer:
 if root is AnimationPlayer:
  return root
 for child in root.get_children():
  var found=_find_animation_player(child)
  if found:
   return found
 return null

func _play_model_animation(preferred:String) -> void:
 if model_animation==null:
  return
 for clip in model_animation.get_animation_list():
  if clip.to_lower()==preferred.to_lower():
   if model_animation.current_animation!=clip:
    model_animation.play(clip)
   return
 if preferred=="Run":
  _play_model_animation("Walk")

func _wander():
 wander=home+Vector3(randf_range(-2.5,2.5),0,randf_range(-2.5,2.5))
 wait=randf_range(2,4)
func _physics_process(d):
 var chase=target!=null and is_instance_valid(target) and anger>=25 and not target.hidden
 var dest=target.global_position if chase else wander
 var delta=dest-global_position
 delta.y=0
 var moving=delta.length()>0.45
 var sp=2.9 if chase else 0.9
 if model_instance:
  _play_model_animation("Run" if chase and moving else ("Walk" if moving else "Idle"))
 if moving:
  var dir=delta.normalized()
  velocity.x=dir.x*sp
  velocity.z=dir.z*sp
  look_at(Vector3(dest.x,global_position.y,dest.z),Vector3.UP)
  walk_time+=d*(10.0 if chase else 5.0)
 else:
  velocity.x=move_toward(velocity.x,0,5*d)
  velocity.z=move_toward(velocity.z,0,5*d)
  if not chase:
   wait-=d
   if wait<=0: _wander()
 if left_leg:
  left_leg.rotation.x=sin(walk_time)*0.45 if moving else move_toward(left_leg.rotation.x,0,d*3)
  right_leg.rotation.x=-sin(walk_time)*0.45 if moving else move_toward(right_leg.rotation.x,0,d*3)
  left_arm.rotation.x=-sin(walk_time)*0.35 if moving else move_toward(left_arm.rotation.x,0,d*3)
  right_arm.rotation.x=sin(walk_time)*0.35 if moving else move_toward(right_arm.rotation.x,0,d*3)
 if not is_on_floor(): velocity.y-=18*d
 else: velocity.y=0
 move_and_slide()

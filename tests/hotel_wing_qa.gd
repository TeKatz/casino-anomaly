extends SceneTree
## Hotel blockout contract; isolated in-memory profile state, no save writes.
const HOTEL = preload("res://gameplay/hotel_wing/main.tscn")
const LOBBY = preload("res://gameplay/tutorial.tscn")

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error("Hotel wing QA: " + reason)
    quit(1)

func _run() -> void:
    var profiles := root.get_node("ProfileManager")
    var previous_slot: int = profiles.get("active_slot")
    var previous_stats: Dictionary = profiles.get("stats")
    var lobby := LOBBY.instantiate() as Node3D
    root.add_child(lobby)
    profiles.set("active_slot", 1)
    profiles.set("stats", {"classic_completions": 0, "completions": 9})
    if bool(lobby.call("_hotel_unlocked")):
        _fail("Other completions unlock the hotel")
        return
    profiles.set("stats", {"classic_completions": 1})
    if not bool(lobby.call("_hotel_unlocked")):
        _fail("Classic completion did not unlock the hotel")
        return
    lobby.call("_refresh_hint")
    var door := lobby.get_node("SideGalleries/EastGallery/AccessBays/ReservedAccess_3") as Node3D
    if not door.has_node("LiftHeaderScreen") or not door.has_node("LiftWestLeaf") or door.has_node("LeftHandle"):
        _fail("Lobby hotel entrance must have an elevator facade")
        return
    var sign := door.get_node("TemporarySign") as Label3D
    if sign.text != "HOTEL WING" and sign.text != "HOTELTRAKT":
        _fail("Unlocked hotel door sign not updated")
        return
    var lobby_player := lobby.get_node("Player") as CharacterBody3D
    lobby_player.global_position = door.to_global(Vector3(0,1.02,1.8))
    var lobby_camera := lobby_player.get_node("Camera3D") as Camera3D
    lobby_camera.look_at(door.to_global(Vector3(0,1.6,0)),Vector3.UP)
    await physics_frame
    await physics_frame
    if not bool(lobby.call("_is_looking_at_access", door)):
        _fail("Hotel entrance cannot be aimed at")
        return
    profiles.set("active_slot", 0)
    if bool(lobby.call("_hotel_unlocked")):
        _fail("Unlock leaked across profiles")
        return
    profiles.set("active_slot", previous_slot)
    profiles.set("stats", previous_stats)
    lobby.queue_free()
    await process_frame
    var hotel := HOTEL.instantiate() as Node3D
    root.add_child(hotel)
    await physics_frame
    await physics_frame
    var player := hotel.get_node("Player") as CharacterBody3D
    var room := hotel.get_node("Room") as Node3D
    var gramophone := room.get_node_or_null("UpperFloor/WestAlcove/ReadingFurnishings/ReadingTable/Gramophone") as Node3D
    var music := hotel.get_node_or_null("GramophoneMusic") as AudioStreamPlayer3D
    if gramophone == null or not gramophone.has_node("Model") or not gramophone.has_node("SoundOrigin") or music == null:
        _fail("Missing hotel gramophone or persistent spatial voice")
        return
    var track := music.stream as AudioStreamOggVorbis
    if track == null:
        _fail("Gramophone Ogg stream missing or wrong resource type")
        return
    if not track.loop or not is_zero_approx(track.loop_offset):
        _fail("Gramophone loop settings incorrect: loop=%s offset=%s" % [track.loop, track.loop_offset])
        return
    if absf(track.get_length() - 210.805374) > 0.15:
        _fail("Gramophone imported duration differs: %.6f seconds (expected 210.805374)" % track.get_length())
        return
    if music.bus != "AMBIENCE" or music.max_distance > 15.0:
        _fail("Gramophone spatial settings incorrect: bus=%s range=%s" % [music.bus, music.max_distance])
        return
    if not music.global_position.is_equal_approx((gramophone.get_node("SoundOrigin") as Marker3D).global_position):
        _fail("Gramophone voice is not anchored to the active room")
        return
    if not room.find_children("*", "AudioStreamPlayer3D", true, false).is_empty():
        # No room-owned gramophone voice may play during preloading.
        for voice in room.find_children("*", "AudioStreamPlayer3D", true, false):
            if voice.name == "GramophoneMusic":
                _fail("Streamed room owns a duplicate gramophone voice")
                return
    var music_id := music.get_instance_id()
    var probe := room.get_node("HotelVoxelGI") as VoxelGI
    if probe.visible and probe.data == null:
        _fail("Empty VoxelGI probe is active")
        return
    if probe.subdiv != VoxelGI.SUBDIV_256:
        _fail("Hotel GI volume must use 256 subdivisions")
        return
    var targets = preload("res://addons/casino_model_preview/voxel_bake_targets.gd")
    for path in [targets.HOTEL_SCENE, targets.HOTEL_ROOM]:
        var target: Dictionary = targets.for_scene(path)
        if target.get("script") != "res://tools/bake_hotel_voxel_gi.gd" or target.get("output") != "res://lighting/hotel_wing.res":
            _fail("Hotel GI offline bake target missing")
            return
    var environment := (hotel.get_node("WorldEnvironment") as WorldEnvironment).environment
    var base: Dictionary = environment.get_meta("_quality_base", {})
    if environment.ambient_light_energy < 0.29 or environment.ambient_light_energy > 0.38 or environment.volumetric_fog_density != 0.0 or not bool(base.get("fog", environment.volumetric_fog_enabled)) or not bool(base.get("ssil", environment.ssil_enabled)):
        _fail("Hotel lighting needs a readable ambient baseline, local haze and screen-space bounce")
        return
    for floor_name: String in ["GroundFloor", "UpperFloor"]:
        var haze := room.get_node_or_null(floor_name + "/CorridorHaze") as FogVolume
        if haze == null or not (haze.material is FogMaterial) or (haze.material as FogMaterial).density <= 0.0 or (haze.material as FogMaterial).density > 0.02:
            _fail("Hotel haze missing or too dense")
            return
        # The corridor must remain readable even without a baked GI asset.
        # Full-width fixtures provide the baseline; directional art accents
        # are separate, and never replace the general wall illumination.
        for index in range(1, 8):
            var fixture_light := room.get_node_or_null(floor_name + "/WarmLight" + str(index)) as OmniLight3D
            if fixture_light == null or fixture_light.omni_range < 4.8 or fixture_light.light_energy < 0.95 or fixture_light.omni_attenuation > 1.4 or fixture_light.light_bake_mode != Light3D.BAKE_STATIC or not fixture_light.distance_fade_enabled:
                _fail("Missing broad corridor fixture with sufficient coverage and bake/shadow fade")
                return
            var shade := room.get_node_or_null(floor_name + "/ArchitecturalDetails/CeilingJoinery/CeilingFixture" + str(index) + "/Shade") as MeshInstance3D
            if shade == null or shade.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
                _fail("Translucent ceiling shade must not cast an opaque shadow")
                return
        for index in [1, 2]:
            var accent := room.get_node_or_null(floor_name + "/ArtworkAccent" + str(index)) as SpotLight3D
            if accent == null or accent.light_bake_mode != Light3D.BAKE_STATIC:
                _fail("Missing directional hotel artwork accent")
                return
    var exclude: Array[RID] = [player.get_rid()]
    var space := hotel.get_world_3d().direct_space_state
    for floor_name: String in ["GroundFloor", "UpperFloor"]:
        var lift := room.get_node(floor_name + "/Elevator")
        if not lift.has_node("CabinFinishing/PortalHeader") or not lift.has_node("CabinFinishing/WestDoorFrame/PortalPier"):
            _fail("Hotel lift portal missing integrated frame")
            return
    # The former decorative wall panel is now a real glazed opening.
    var window := room.get_node("Stairwell/LandingWindow") as Node3D
    var glass := window.get_node("Glass") as StaticBody3D
    var city := room.get_node("CityExterior") as Node3D
    var sight_from := room.to_global(Vector3(0, 3.3, -3.55))
    var sight_to := room.to_global(Vector3(0, 3.3, -6.0))
    var window_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(sight_from, sight_to, 1, exclude))
    if window_hit.is_empty() or window_hit.get("collider") != glass:
        _fail("Landing window has no solid safety glazing")
        return
    var through_glass: Array[RID] = [player.get_rid(), glass.get_rid()]
    if not space.intersect_ray(PhysicsRayQueryParameters3D.create(sight_from, sight_to, 1, through_glass)).is_empty():
        _fail("Opaque landing wall still blocks the actual window opening")
        return
    for x: float in [-1.6, 1.6]:
        var side_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(room.to_global(Vector3(x, 3.3, -3.55)), room.to_global(Vector3(x, 3.3, -6.0)), 1, exclude))
        if side_hit.is_empty() or not window.is_ancestor_of(side_hit.get("collider")):
            _fail("Window side wall lost its collision")
            return
    if city.find_children("*", "CollisionObject3D", true, false).size() != 0 or city.find_children("*", "Light3D", true, false).size() != 0:
        _fail("Exterior skyline must be render-only without dynamic lights")
        return
    var night_sky := city.get_node_or_null("NightSky") as MeshInstance3D
    var sky_material := night_sky.material_override as ShaderMaterial if night_sky != null else null
    if sky_material == null or sky_material.shader == null:
        _fail("Missing exterior HDR sky material")
        return
    var panorama := sky_material.get_shader_parameter("night_panorama") as Texture2D
    if panorama == null or panorama.get_width() != 4096 or panorama.get_height() != 2048:
        _fail("Missing or incorrectly imported 4K night panorama")
        return
    if night_sky.gi_mode != GeometryInstance3D.GI_MODE_DISABLED or night_sky.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
        _fail("Exterior sky must not affect interior GI or shadows")
        return
    for tier: String in ["Near", "Middle", "Far"]:
        if city.get_node(tier).get_child_count() < 5:
            _fail("Missing depth layer in city exterior: " + tier)
            return
    var near_tower := city.get_node("Near/WestResidential/MainMass") as MeshInstance3D
    var far_tower := city.get_node("Far/NorthCenter/MainMass") as MeshInstance3D
    if near_tower.mesh == null or far_tower.mesh == null or near_tower.global_position.z - far_tower.global_position.z < 35.0:
        _fail("City exterior has no actual 3D depth")
        return
    var pane_mesh := glass.get_node("Mesh") as MeshInstance3D
    var pane_material := pane_mesh.material_override as ShaderMaterial
    if pane_material == null or pane_material.shader == null or pane_material.shader.resource_path != "res://gameplay/hotel_wing/window_glass.gdshader":
        _fail("Window must use the dedicated low-glare glass shader")
        return
    var facade_styles: Dictionary = {}
    var building_count := 0
    for tier: String in ["Near", "Middle", "Far"]:
        for tower in city.get_node(tier).get_children():
            var mass := tower.get_node_or_null("MainMass") as MeshInstance3D
            if mass == null:
                _fail("City building lost its authored main mass")
                return
            var material := mass.material_override as ShaderMaterial
            if material == null or material.shader == null:
                _fail("City building lost its facade shader")
                return
            facade_styles[material.get_shader_parameter("facade_style")] = true
            building_count += 1
    if building_count != 22 or facade_styles.size() != 4 or not city.has_node("Middle/CentralTower/FacadeArchitecture/DecoCrownUpper"):
        _fail("City phase two architectural variety is incomplete")
        return
    # A complete fitted facade grid is required for every windowed cuboid.
    for candidate in city.find_children("*", "MeshInstance3D", true, false):
        var mesh_node := candidate as MeshInstance3D
        var mat := mesh_node.material_override as ShaderMaterial
        if mat == null or mat.shader == null:
            _fail("City geometry bypasses unified exterior fog")
            return
        if mat.shader.resource_path.ends_with("city_facade.gdshader"):
            # Headless RenderingServer does not supply implicit shader
            # defaults. Every facade/trim material declares this explicitly.
            var solid: Variant = mat.get_shader_parameter("solid_surface")
            if typeof(solid) != TYPE_BOOL:
                _fail("Missing explicit facade surface type: " + str(mesh_node.get_path()))
                return
            if solid == false:
                var cuboid := mesh_node.mesh as BoxMesh
                if cuboid == null or mesh_node.get_instance_shader_parameter("building_extent") != cuboid.size:
                    _fail("Facade window layout does not match mesh extents: " + str(mesh_node.get_path()))
                    return
        elif mat.shader.resource_path != "res://gameplay/hotel_wing/city_sky.gdshader":
            _fail("Unexpected shader without exterior fog: " + str(mesh_node.get_path()))
            return
        if str(mesh_node.name).begins_with("MetalFin") or str(mesh_node.name).begins_with("FrontPier"):
            _fail("Old scaffold-like facade geometry remains")
            return
    var wings := city.get_node("LateralDistricts") as Node3D
    for side: String in ["West", "East"]:
        var wing := wings.get_node(side) as Node3D
        if wing.get_child_count() < 10:
            _fail("Missing side skyline coverage: " + side)
            return
        var closest := wing.get_node("Tower01/MainMass") as MeshInstance3D
        if absf(closest.position.x + (closest.get_parent() as Node3D).position.x) < 10.0:
            _fail("Side skyline is too close to the hotel")
            return
    # Sample actual ramp heights, landing, both corridors and their joins.
    var points := [
        Vector3(-0.89,0,0.3), Vector3(-0.89,0,0.0),
        Vector3(-0.89,0.8,-1.35), Vector3(-0.89,1.6,-2.7),
        Vector3(0,1.6,-3.5), Vector3(0.89,1.6,-2.7),
        Vector3(0.89,2.4,-1.35), Vector3(0.89,3.2,0.0),
        Vector3(0.89,3.2,0.3), Vector3(0,3.2,6.5)
    ]
    # Decorative box joints must butt together rather than share exposed
    # coplanar faces. Validate the repeated door and alcove geometry on
    # both floors (collision shapes are intentionally untouched).
    for floor_name: String in ["GroundFloor", "UpperFloor"]:
        var level := room.get_node(floor_name) as Node3D
        for side: String in ["West", "East"]:
            for index in range(1, 7):
                var joinery := level.get_node(side + "Door" + str(index) + "/Joinery")
                var lintel := joinery.get_node("Lintel") as MeshInstance3D
                var lintel_bottom := lintel.position.y - (lintel.mesh as BoxMesh).size.y * 0.5
                for jamb_name: String in ["LeftJamb", "RightJamb"]:
                    var jamb := joinery.get_node(jamb_name) as MeshInstance3D
                    var jamb_top := jamb.position.y + (jamb.mesh as BoxMesh).size.y * 0.5
                    if not is_equal_approx(jamb_top, lintel_bottom):
                        _fail("Door frame must have a non-overlapping butt joint")
                        return
                var crown := joinery.get_node("HeaderCrown") as MeshInstance3D
                if not is_equal_approx(lintel.position.y + (lintel.mesh as BoxMesh).size.y * 0.5, crown.position.y - (crown.mesh as BoxMesh).size.y * 0.5):
                    _fail("Door crown overlaps lintel")
                    return
            var alcove := level.get_node(side + "Alcove")
            var decor := alcove.get_node("ArchitecturalDetails")
            for pair: Array in [["BackCrown", "ReturnCrown"], ["BackBase", "ReturnBase"], ["BackChairRail", "ReturnChairRail"]]:
                var back := decor.get_node(pair[0]) as MeshInstance3D
                var back_inner := absf(back.position.x) - (back.mesh as BoxMesh).size.x * 0.5
                for i in range(2):
                    var piece := decor.get_node(pair[1] + str(i)) as MeshInstance3D
                    var return_outer := absf(piece.position.x) + (piece.mesh as BoxMesh).size.x * 0.5
                    if not is_equal_approx(return_outer, back_inner):
                        _fail("Alcove trim overlaps its rear corner")
                        return
            var portal := level.get_node("ArchitecturalDetails/AlcoveJoinery")
            for index in range(2):
                var prefix := side + "Portal" + str(index)
                var pilaster := portal.get_node(prefix + "Pilaster") as MeshInstance3D
                var plinth := portal.get_node(prefix + "Plinth") as MeshInstance3D
                var capital := portal.get_node(prefix + "Capital") as MeshInstance3D
                var lower := pilaster.position.y - (pilaster.mesh as BoxMesh).size.y * 0.5
                var upper := pilaster.position.y + (pilaster.mesh as BoxMesh).size.y * 0.5
                if not is_equal_approx(lower, plinth.position.y + (plinth.mesh as BoxMesh).size.y * 0.5) or not is_equal_approx(upper, capital.position.y - (capital.mesh as BoxMesh).size.y * 0.5):
                    _fail("Alcove pilaster intersects its plinth or capital")
                    return
    var closure_mesh := room.get_node("Stairwell/LowerRightClosure/Mesh") as MeshInstance3D
    var final_tread := room.get_node("Stairwell/UpperFlight/Tread_10") as MeshInstance3D
    var closure_top := closure_mesh.global_position.y + (closure_mesh.mesh as BoxMesh).size.y * 0.5
    var closure_front := closure_mesh.global_position.z + (closure_mesh.mesh as BoxMesh).size.z * 0.5
    var tread_front := final_tread.global_position.z + (final_tread.mesh as BoxMesh).size.z * 0.5
    if closure_top < 2.599 or closure_front < tread_front + 0.05 or closure_mesh.material_override != (room.get_node("Stairwell/WestWall/Mesh") as MeshInstance3D).material_override:
        _fail("Stair closure must cover the red tread face with full-height plaster")
        return
    # Both corridors are six doors per side with a fully walkable central
    # recess on either side. Check authored dimensions and real collision,
    # including the shoulder transitions into the original stairwell.
    var clock := room.get_node("GroundFloor/EastAlcove/HotelClock") as Node3D
    var angles: Vector3 = clock.call("hand_angles", 3, 30, 0)
    if not is_equal_approx(angles.x, -TAU * 3.5 / 12.0) or not is_equal_approx(angles.y, -PI) or not is_zero_approx(angles.z):
        _fail("Live hotel clock angles are incorrect")
        return
    if not clock.has_node("HourHand/Needle") or not clock.has_node("MinuteHand/Needle") or not clock.has_node("SecondHand/Needle"):
        _fail("Live clock requires independent hands")
        return
    var exhibit := room.get_node("UpperFloor/EastAlcove/GalleryFurnishings")
    if exhibit.has_node("PortraitPedestal/PortraitBust") or exhibit.has_node("HistoricLandscape") or exhibit.has_node("FramedArtwork") or not exhibit.has_node("PortraitPedestal/CeramicExhibit/Model") or not exhibit.has_node("OvalPortrait/Model"):
        _fail("Gallery must not reuse the bust, duplicate painting or reflective frame")
        return
    var gallery_alcove := exhibit.get_parent() as Node3D
    var gallery_plaque := gallery_alcove.get_node("GalleryPlaque") as Node3D
    var gallery_field := gallery_alcove.get_node("ArchitecturalDetails/UpperField1") as MeshInstance3D
    var gallery_field_size := (gallery_field.mesh as BoxMesh).size
    var plaque_backing := gallery_plaque.get_node("Backing") as MeshInstance3D
    var plaque_size := (plaque_backing.mesh as BoxMesh).size
    var plaque_face := gallery_plaque.get_node("Face") as MeshInstance3D
    var plaque_face_size := (plaque_face.mesh as BoxMesh).size
    var plaque_edge := gallery_plaque.get_node("FrameTop") as MeshInstance3D
    var plaque_edge_size := (plaque_edge.mesh as BoxMesh).size
    if absf(gallery_plaque.position.z) > 0.001 or gallery_plaque.position.x > gallery_field.position.x - gallery_field_size.x * 0.5 or gallery_plaque.position.y + plaque_size.y * 0.5 >= 2.335 or gallery_plaque.position.y - plaque_size.y * 0.5 <= 1.58:
        _fail("Gallery sign must be centered above the vase and inside the textile field")
        return
    if plaque_face.position.z + plaque_face_size.z * 0.5 >= plaque_edge.position.z + plaque_edge_size.z * 0.5 or plaque_face_size.y * 0.5 >= plaque_edge.position.y - plaque_edge_size.y * 0.5:
        _fail("Gallery sign face and frame must not overlap on visible planes")
        return
    var artwork_textures := {}
    for artwork_name: String in ["HarbourStudy", "BotanicalStudy"]:
        var artwork := exhibit.get_node_or_null(artwork_name + "/Print") as MeshInstance3D
        if artwork == null or not (artwork.mesh is QuadMesh):
            _fail("Gallery requires original framed matte artwork")
            return
        var artwork_material := artwork.material_override as StandardMaterial3D
        if artwork_material == null or artwork_material.albedo_texture == null or artwork_material.metallic_specular > 0.1 or artwork_material.roughness < 0.95:
            _fail("Gallery artwork must use matte materials without reflective glass")
            return
        artwork_textures[artwork_material.albedo_texture.resource_path] = true
    if artwork_textures.size() != 2:
        _fail("Gallery artwork must use distinct images")
        return
    var room_door_count := 0
    for floor_name: String in ["GroundFloor", "UpperFloor"]:
        var floor := room.get_node(floor_name) as Node3D
        var y := 0.0 if floor_name == "GroundFloor" else 3.2
        var slab := floor.get_node("Floor/CollisionShape3D") as CollisionShape3D
        var slab_size := (slab.shape as BoxShape3D).size
        if slab_size.x < 5.1 or slab_size.z < 24.0:
            _fail("Corridor dimensions too small")
            return
        for side: String in ["West", "East"]:
            var sign_x := -1.0 if side == "West" else 1.0
            var alcove := floor.get_node(side + "Alcove") as Node3D
            var alcove_slab := alcove.get_node("Floor/CollisionShape3D") as CollisionShape3D
            var alcove_size := (alcove_slab.shape as BoxShape3D).size
            if alcove_size.x < 2.0 or alcove_size.z < 4.5:
                _fail("Alcove has insufficient furniture space")
                return
            for i in range(1, 7):
                var room_door := floor.get_node_or_null(side + "Door" + str(i)) as StaticBody3D
                if room_door == null:
                    _fail("Missing room door")
                    return
                room_door_count += 1
                if (i <= 3 and room_door.position.z >= 9.6) or (i > 3 and room_door.position.z <= 14.4):
                    _fail("Door is inside or on wrong side of alcove")
                    return
                points.append(Vector3(sign_x * 2.15, y, room_door.position.z))
            for z: float in [10.2, 12.0, 13.8]:
                # Furniture now occupies the rear of each alcove. Preserve the full front approach.
                for x: float in [2.35, 2.8, 3.45]:
                    points.append(Vector3(sign_x * x, y, z))
            var wall_ray := PhysicsRayQueryParameters3D.create(Vector3(sign_x * 4.4, y + 1.3, 12.0), Vector3(sign_x * 5.5, y + 1.3, 12.0), 1, exclude)
            var wall_hit := space.intersect_ray(wall_ray)
            if wall_hit.is_empty() or wall_hit.get("collider") != alcove.get_node("BackWall"):
                _fail("Alcove rear wall missing collision")
                return
            var shoulder_ray := PhysicsRayQueryParameters3D.create(Vector3(sign_x * 2.35, y + 1.3, 0.6), Vector3(sign_x * 2.35, y + 1.3, -0.5), 1, exclude)
            var shoulder_hit := space.intersect_ray(shoulder_ray)
            if shoulder_hit.is_empty() or shoulder_hit.get("collider") != floor.get_node(side + "StairShoulder"):
                _fail("Stair shoulder is open")
                return
        for z: float in [0.5, 2.0, 4.0, 6.0, 8.0, 9.6, 12.0, 14.4, 16.0, 18.0, 20.0, 22.0, 23.4]:
            points.append(Vector3(0, y, z))
    # Each uniquely furnished alcove has a collision body in its intended
    # footprint, without replacing the open approach tested above.
    for entry in [
        ["GroundFloor/WestAlcove/LoungeFurnishings/Sofa", Vector3(-4.45, 0.38, 11.44)],
        ["GroundFloor/EastAlcove/ConsoleFurnishings/Console", Vector3(4.52, 0.45, 12.0)],
        ["UpperFloor/WestAlcove/ReadingFurnishings/Armchair0", Vector3(-4.44, 3.65, 10.75)],
        ["UpperFloor/EastAlcove/GalleryFurnishings/PortraitPedestal", Vector3(4.49, 3.7, 12.0)]
    ]:
        var furnishing := room.get_node_or_null(entry[0]) as StaticBody3D
        var center: Vector3 = entry[1]
        var furniture_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0, center.y, center.z), center, 1, exclude))
        if furnishing == null or furniture_hit.is_empty() or furniture_hit.get("collider") != furnishing:
            _fail("Missing or incorrect furniture collision: " + str(entry[0]))
            return
    for floor_name: String in ["GroundFloor", "UpperFloor"]:
        var portals := room.get_node(floor_name + "/ArchitecturalDetails/SpatialPortals")
        if portals.get_child_count() != 4:
            _fail("Missing corridor spatial portals")
            return
        var dressing := room.get_node_or_null(floor_name + "/ArchitecturalDetails/HotelDressing")
        if dressing == null or not dressing.has_node("WestWall/LiftDirectory") or not dressing.has_node("EastWall/FireAlarm/Model"):
            _fail("Missing hotel-specific wall dressing")
            return
        if not dressing.find_children("*", "CollisionObject3D", true, false).is_empty():
            _fail("Wall-mounted hotel decoration added unnecessary collisions")
            return
        for wall_name: String in ["WestWall", "EastWall"]:
            for mount in dressing.get_node(wall_name).get_children():
                var wall_mount := mount as Node3D
                if wall_mount == null or absf(absf(wall_mount.position.x) - 2.7655) > 0.003:
                    _fail("Hotel wall decoration not attached to its wall field")
                    return
        var wall_field := room.get_node(floor_name + "/ArchitecturalDetails/WallJoinery/WestStairSideUpperField0") as MeshInstance3D
        var wall_material := wall_field.material_override as StandardMaterial3D
        if wall_material == null or wall_material.albedo_texture == null or not wall_material.normal_enabled or wall_material.normal_texture == null or wall_material.roughness_texture == null:
            _fail("Hotel wall panels must use full PBR maps")
            return
        var expected_portal_z := [3.35, 6.05, 17.95, 20.65]
        for wall_side: String in ["West", "East"]:
            for section: String in ["StairSide", "LobbySide"]:
                var backing := room.get_node(floor_name + "/" + wall_side + "Wall" + section + "/Mesh") as MeshInstance3D
                var backing_material := backing.material_override as StandardMaterial3D
                if backing_material == null or backing_material.albedo_texture == null or not backing_material.albedo_texture.resource_path.contains("smoke_speckled_veneer"):
                    _fail("Corridor wall backing must be timber")
                    return
            if room.has_node(floor_name + "/ArchitecturalDetails/FloorTrim/" + wall_side + "RunnerBorder"):
                _fail("Obsolete gold runner mesh remains")
                return
        if dressing.has_node("EastWall/FireAlarm/Caption"):
            _fail("Redundant alarm caption remains")
            return
        var corridor_floor := room.get_node(floor_name + "/Floor/Mesh") as MeshInstance3D
        var runner := corridor_floor.material_override as ShaderMaterial
        if runner == null or runner.shader == null or runner.shader.resource_path != "res://gameplay/hotel_wing/carpet_runner.gdshader":
            _fail("Missing single-surface hotel carpet runner")
            return
        # The dummy headless renderer may return null for a shader's default
        # uniform. Non-default overrides must still be checked below.
        var corridor_style: Variant = runner.get_shader_parameter("alcove_style")
        if (corridor_style != null and corridor_style != 0) or not runner.shader.code.contains("uniform int alcove_style : hint_range(0, 4) = 0;"):
            _fail("Corridor runner must retain corridor layout")
            return
        for side_index in range(2):
            var side: String = ["WestAlcove", "EastAlcove"][side_index]
            var alcove := room.get_node(floor_name + "/" + side)
            var carpet_mesh := alcove.get_node("Floor/Mesh") as MeshInstance3D
            var rug := carpet_mesh.material_override as ShaderMaterial
            var style: int = side_index + (1 if floor_name == "GroundFloor" else 3)
            if rug == null or rug.shader != runner.shader or rug.get_shader_parameter("alcove_style") != style:
                _fail("Alcove rug has wrong authored style")
                return
            if not carpet_mesh.is_in_group("hall_carpet_surface") or not alcove.has_node("Floor/CollisionShape3D"):
                _fail("Alcove rug changed the existing floor contract")
                return
            if not alcove.has_node("ArchitecturalDetails/CeilingFixture/DecoCanopyBead") or not alcove.has_node("ArchitecturalDetails/LowerInset0/InlayTop"):
                _fail("Missing alcove decorative joinery")
                return
        for fixture_index in range(1, 8):
            var fixture := room.get_node(floor_name + "/ArchitecturalDetails/CeilingJoinery/CeilingFixture" + str(fixture_index))
            if not fixture.has_node("DecoCanopyPlate") or not fixture.has_node("DecoShadeRib7") or not fixture.find_children("*", "CollisionObject3D", true, false).is_empty():
                _fail("Ceiling fixture ornament must remain render-only")
                return
        for coffer_index in range(7):
            if not room.has_node(floor_name + "/ArchitecturalDetails/CeilingJoinery/Coffer" + str(coffer_index) + "/BrassBorderEast"):
                _fail("Missing coffer border")
                return
        for index in range(portals.get_child_count()):
            var portal := portals.get_child(index) as Node3D
            if absf(portal.position.z - expected_portal_z[index]) > 0.002:
                _fail("Hotel portal not centered between room doors")
                return
            for wall_name: String in ["WestWall", "EastWall"]:
                for fixture in dressing.get_node(wall_name).get_children():
                    var fixture_node := fixture as Node3D
                    if absf(fixture_node.position.z - portal.position.z) < 0.60:
                        _fail("Wall decoration intersects a corridor portal")
                        return
        for portal in portals.get_children():
            if not portal.has_node("WestPier/CollisionShape3D") or not portal.has_node("EastPier/CollisionShape3D") or not portal.has_node("Transom/CollisionShape3D"):
                _fail("Incomplete structural portal")
                return
            var beam := portal.get_node("Transom/MainBeam") as MeshInstance3D
            var cap := portal.get_node("WestPier/Capital") as MeshInstance3D
            var beam_bottom := beam.global_position.y - (beam.mesh as BoxMesh).size.y * 0.5
            var cap_top := cap.global_position.y + (cap.mesh as BoxMesh).size.y * 0.5
            var beam_material := beam.material_override as StandardMaterial3D
            if not is_equal_approx(beam_bottom, cap_top):
                _fail("Portal transom floats above its capital")
                return
            if beam_material == null or beam_material.albedo_texture == null or not beam_material.normal_enabled or beam_material.normal_texture == null or beam_material.roughness_texture == null:
                _fail("Portal beam missing PBR wood finish")
                return
    # Each authored room door has its own numbered joinery. The details
    # are visual only: the existing physical architecture remains authoritative.
    var numbers := {}
    for floor_name: String in ["GroundFloor", "UpperFloor"]:
        var floor := room.get_node(floor_name) as Node3D
        if not floor.has_node("ArchitecturalDetails/CeilingJoinery") or not floor.has_node("ArchitecturalDetails/AlcoveJoinery"):
            _fail("Missing authored architectural detail groups")
            return
        for side: String in ["West", "East"]:
            for i in range(1, 7):
                var joinery := floor.get_node(side + "Door" + str(i) + "/Joinery")
                var plaque := joinery.get_node_or_null("RoomNumber") as Label3D
                if plaque == null or numbers.has(plaque.text) or not joinery.has_node("HandleLever"):
                    _fail("Missing or duplicate room number / door hardware")
                    return
                numbers[plaque.text] = true
                if not joinery.find_children("*", "CollisionObject3D", true, false).is_empty():
                    _fail("Decorative door joinery changed the collision contract")
                    return
    if numbers.size() != 24 or not room.has_node("Stairwell/ArchitecturalDetails/WestWallHandrail"):
        _fail("Missing hotel architectural finishing")
        return
    if room_door_count != 24:
        _fail("Expected 24 hotel room doors")
        return
    if not is_equal_approx(player.position.z, 25.65):
        _fail("Player spawn must be near new lobby door")
        return
    for y: float in [0.0, 3.2]:
        for z: float in [23.8, 24.2, 24.8, 25.65, 26.4]:
            points.append(Vector3(0, y, z))
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.34
    capsule.height = 1.87
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape = capsule
    query.exclude = exclude
    query.collision_mask = 1
    for p: Vector3 in points:
        var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*0.45,p-Vector3.UP*0.45,1,exclude))
        if hit.is_empty() or absf((hit["position"] as Vector3).y-p.y)>0.035:
            _fail("Missing or incorrect walkable surface at " + str(p))
            return
        query.transform = Transform3D(Basis.IDENTITY,p+Vector3.UP*1.16)
        if not space.intersect_shape(query,1).is_empty():
            _fail("Player headroom or route obstructed at " + str(p))
            return
    # Independent state, one-shot dev override, actual handoff and completion.
    var hotel_state = hotel.get("state")
    var casino_state := root.get_node("LoopState")
    var casino_before: int = casino_state.get("correct_streak")
    if not bool(hotel.call("debug_select_next_anomaly", "hotel_wrong_room_number")):
        _fail("Hotel developer override not accepted")
        return
    var menu := player.get_node("AnomalyDevMenu") as CanvasLayer
    menu.call("_open_menu")
    if not menu.visible or (menu.get("level_filter") as OptionButton).get_selected_id() != 1:
        _fail("Hotel developer dropdown did not select hotel")
        return
    menu.call("_close_menu")
    player.global_position = Vector3(0, 4.22, 25.65)
    var camera := player.get_node("Camera3D") as Camera3D
    camera.look_at(Vector3(-0.44, 4.48, 2.985 + 24.0), Vector3.UP)
    await physics_frame
    await physics_frame
    if int(hotel.call("_choice_under_crosshair")) != 0:
        _fail("Physical normal button is not aimable")
        return
    var upper_lift := room.get_node("UpperFloor/Elevator") as Node3D
    var lower_lift := room.get_node("GroundFloor/Elevator") as Node3D
    hotel.call("_update_prompt")
    if int(upper_lift.get("focused")) != 0 or not (upper_lift.get_node("NormalButton/FocusUnderline") as MeshInstance3D).visible or (upper_lift.get_node("AnomalyButton/FocusUnderline") as MeshInstance3D).visible:
        _fail("Normal focus feedback not exclusive")
        return
    var upper_ring := upper_lift.get_node("NormalButton/FocusRing") as MeshInstance3D
    var lower_ring := lower_lift.get_node("NormalButton/FocusRing") as MeshInstance3D
    if upper_ring.material_override == lower_ring.material_override:
        _fail("Elevator button materials shared between cabins")
        return
    camera.look_at(Vector3(0.44, 4.48, 26.985), Vector3.UP)
    await physics_frame
    hotel.call("_update_prompt")
    if int(upper_lift.get("focused")) != 1 or (upper_lift.get_node("NormalButton/FocusUnderline") as MeshInstance3D).visible:
        _fail("Focus did not switch to anomaly")
        return
    camera.look_at(Vector3(0, 5.3, 27.1), Vector3.UP)
    await physics_frame
    hotel.call("_update_prompt")
    if int(upper_lift.get("focused")) != -1:
        _fail("Looking away did not clear focus")
        return
    camera.look_at(Vector3(-0.44, 4.48, 26.985), Vector3.UP)
    await physics_frame
    if not bool(hotel.call("_commit_choice", false)) or bool(hotel.call("_commit_choice", false)):
        _fail("Decision must be accepted exactly once")
        return
    if bool(player.get("interaction_locked")) or int(upper_lift.get("selected")) != 0 or (upper_lift.get_node("TransitThreshold") as StaticBody3D).collision_layer != 1:
        _fail("Ride must allow look/movement and guard the threshold")
        return
    # Mouse input and actual body movement must remain live during closure.
    # Align to cabin axes before the movement test so its lateral motion
    # cannot accidentally change the forward coordinate under test.
    camera.look_at(camera.global_position + Vector3(0, 0, 1), Vector3.UP)
    var previous_yaw := player.rotation.y
    player.call("_apply_look", Vector2(30, 0))
    if is_equal_approx(player.rotation.y, previous_yaw):
        _fail("Camera did not respond during elevator ride")
        return
    player.rotation.y = previous_yaw
    var start_x := player.global_position.x
    Input.action_press("casino_move_right")
    for frame in range(10):
        await physics_frame
    Input.action_release("casino_move_right")
    if absf(player.global_position.x - start_x) < 0.05:
        _fail("Movement frozen during elevator ride")
        return
    var guard_ray := PhysicsRayQueryParameters3D.create(Vector3(0, 4.5, 25.0), Vector3(0, 4.5, 23.5), 1, exclude)
    var guard_hit := space.intersect_ray(guard_ray)
    if guard_hit.is_empty() or guard_hit.get("collider") != upper_lift.get_node("TransitThreshold"):
        _fail("Moving door does not have a safe transit boundary")
        return
    var first_room_id := room.get_instance_id()
    var frames := 0
    while int(hotel.get("phase")) != 0 and frames < 600:
        await physics_frame
        await process_frame
        frames += 1
    if int(hotel.get("phase")) != 0 or hotel_state.streak != 1 or hotel_state.anomaly_id != "hotel_wrong_room_number":
        _fail("Elevator did not hand off to forced next anomaly")
        return
    var second := hotel.get("room") as Node3D
    var next_music := hotel.get_node_or_null("GramophoneMusic") as AudioStreamPlayer3D
    var next_anchor := second.get_node("UpperFloor/WestAlcove/ReadingFurnishings/ReadingTable/Gramophone/SoundOrigin") as Marker3D
    if next_music == null or next_music.get_instance_id() != music_id or next_music.stream != track or not next_music.global_position.is_equal_approx(next_anchor.global_position):
        _fail("Gramophone voice was replaced or left behind during hotel handoff")
        return
    var next_probe := second.get_node("HotelVoxelGI") as VoxelGI
    if next_probe.visible and next_probe.data == null:
        _fail("Hotel handoff activated an empty VoxelGI probe")
        return
    var next_haze := second.get_node_or_null("GroundFloor/CorridorHaze") as FogVolume
    if next_haze == null or not next_haze.is_visible_in_tree():
        _fail("Hotel local haze did not survive streaming")
        return
    var next_city := second.get_node_or_null("CityExterior") as Node3D
    if next_city == null or not next_city.is_visible_in_tree() or not next_city.has_node("Near/WestResidential/MainMass") or not next_city.has_node("Far/NorthCenter/MainMass") or not next_city.has_node("LateralDistricts/East/Tower10/MainMass"):
        _fail("City exterior did not survive staged room assembly and elevator handoff")
        return
    if second.get_instance_id() == first_room_id or player.get_parent() != hotel or (second.get_node("UpperFloor/EastDoor3/Joinery/RoomNumber") as Label3D).text != "606":
        _fail("Persistent player or anomaly failed")
        return
    var arrival := second.get_node("GroundFloor/Elevator") as Node3D
    if (arrival.get_node("TransitThreshold") as StaticBody3D).collision_layer != 0 or bool(player.get("interaction_locked")):
        _fail("Arrival cabin did not restore unrestricted exit")
        return
    if absf(second.to_local(player.global_position).z - 25.65) > 0.20 or absf(second.to_local(player.global_position).y - 1.02) > 0.15 or not is_equal_approx(player.rotation.y, previous_yaw):
        _fail("Cabin relative position was not preserved")
        return
    var isolated = preload("res://gameplay/hotel_wing/hotel_loop_state.gd").new()
    isolated.anomaly_id = "hotel_wrong_room_number"
    if bool(isolated.decide(false)["correct"]) or isolated.streak != 0:
        _fail("Hotel mistake did not reset")
        return
    isolated.anomaly_id = ""
    for i in range(12):
        isolated.decide(false)
    if not isolated.completed or isolated.streak != 12 or not isolated.decide(false).is_empty() or int(casino_state.get("correct_streak")) != casino_before:
        _fail("Hotel completion or Casino state isolation failed")
        return
    hotel.queue_free()
    await process_frame
    print("Casino Anomaly Hotel Wing blockout QA PASS")
    root.get_node("AudioDirector").call("request_quit")

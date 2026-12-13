# A — Generated Parameter Tables

Generated from `config/tuning.json` **v1.3.5** by `tools/build_docs.py`. DO NOT EDIT.

`tuning.json` is the only authority for every constant in this project. If a value appears in prose anywhere in this document set, the value in this appendix wins.

## A.1 Balance derivation

- **gravity_destabilising_stiffness_nm_per_rad** = 971.19  
  `chassis.total_mass_kg * 9.81 * com_height_above_rear_contact_m`  
  Any PD proportional gain below this value cannot hold the bike up. GDD v1.0 used 250.0 (3.9x too small). max_roll_torque 320.0 Nm caps gravity compensation at 18.4 deg of lean. The v1.0 balance loop was non-functional by construction.  

- **static_hold_torque_at_max_lean_nm** = 649.8  
  `gravity_destabilising_stiffness_nm_per_rad * sin(radians(max_lean_angle_deg))`  

## A.2 Parameter values

| Path | Value |
| --- | --- |
| `balance_derivation.corner` | HARD ENDURO 300cc + 75 kg rider |
| `balance_derivation.com_height_above_rear_contact_m` | 0.55 |
| `balance_derivation.com_horizontal_offset_from_rear_contact_m` | 0.6525 |
| `balance_derivation.inertia_com_roll_kgm2` | 26 |
| `balance_derivation.inertia_com_pitch_kgm2` | 42 |
| `balance_derivation.gravity_destabilising_stiffness_nm_per_rad` | 971.19 |
| `balance_derivation.inertia_about_contact_line_roll_kgm2` | 80.45 |
| `balance_derivation.inertia_about_contact_line_pitch_kgm2` | 173.09 |
| `balance_derivation.gravity_pitch_moment_at_level_nm` | 1152.16 |
| `balance_derivation.static_hold_torque_at_max_lean_nm` | 649.8 |
| `balance_presets.assist.lean_sensitivity` | 1600 |
| `balance_presets.assist.stabilization_damping` | 248 |
| `balance_presets.assist.max_roll_torque` | 1400 |
| `balance_presets.assist.derived` | Kp = 1.65 * G; wn = sqrt((Kp-G)/I_contact_roll) = 2.80 rad/s; Kd = 2*0.55*sqrt((Kp-G)*I_contact_roll) = 247... |
| `balance_presets.assist.feel` | Trackable lean setpoint. This IS an assist. Declared honestly; see 03_CONTROLS.md. |
| `balance_presets.sim.lean_sensitivity` | 1100 |
| `balance_presets.sim.stabilization_damping` | 143 |
| `balance_presets.sim.max_roll_torque` | 700 |
| `balance_presets.sim.derived` | Kp = 1.13 * G; wn = 1.27 rad/s; Kd = 2*0.70*sqrt((Kp-G)*I_contact_roll) = 142.5 (zeta 0.70) |
| `balance_presets.sim.feel` | Barely stable. Player does the balancing. Unlock at Balance Assist slider 0. |
| `torque_budget.roll_clamp_source` | balance_presets.<active_preset>.max_roll_torque |
| `torque_budget.roll_clamp_note` | NOT duplicated here (v1.2.1, flagged C6). The roll clamp is per-preset: assist 1400, sim 700. A second roll... |
| `torque_budget.pitch_clamp_nm` | 2200 |
| `torque_budget.pitch_clamp_derived` | 1.222 * clutch_pop_pitch_couple_nm (1800.0) = 2200.0. Directive 5 requires >= 20% headroom above maximum st... |
| `torque_budget.yaw_clamp_nm` | 300 |
| `torque_budget.yaw_clamp_derived` | Steady-state yaw demand at max lean and 3 m/s is ~100 Nm (0.719 rad/s target error * 140 Nm/(rad/s)). 300 N... |
| `torque_budget.envelope_rule` | normalised_demand = \|roll\|/roll_clamp + \|pitch\|/pitch_clamp + \|yaw\|/yaw_clamp; if > 1.0, roll is sati... |
| `rider_input.max_lean_angle_deg` | 42 |
| `rider_input.tilt_full_scale_deg` | 58 |
| `rider_input.gyro_deadzone_deg` | 2 |
| `rider_input.tilt_filter_speed_low` | 12 |
| `rider_input.tilt_filter_speed_high` | 22 |
| `rider_input.tilt_filter_speed_threshold_mps` | 6 |
| `rider_input.recenter_sample_duration_s` | 0.5 |
| `rider_input.recenter_auto_idle_s` | 20 |
| `rider_input.rider_mass_kg` | 75 |
| `rider_input.weight_shift_lerp_speed` | 12 |
| `rider_input.weight_return_rate` | 6.5 |
| `rider_input.touch_assist_torque_max` | 110 |
| `rider_input.touch_assist_deadzone` | 0.06 |
| `rider_input.weight_pitch_impulse_gain` | 65 |
| `rider_input.pitch_damping` | 35 |
| `rider_input.dab_max_speed_mps` | 3.5 |
| `rider_input.dab_upright_torque` | 180 |
| `chassis.bike_mass_kg` | 105 |
| `chassis.rider_mass_kg` | 75 |
| `chassis.total_mass_kg` | 180 |
| `chassis.wheelbase_m` | 1.45 |
| `chassis.center_of_mass` | 0, 0, 0 |
| `chassis.center_of_mass_note` | SET TO ZERO BY DESIGN. The body origin IS the CoM. Geometry is authored around it. This removes the origin-... |
| `chassis.inertia_kgm2` | 42, 47, 26 |
| `chassis.inertia_note` | Authored about the CoM (pitch X, yaw Y, roll Z). Roll 26.0 implies r_g = 0.38 m, consistent with a rider to... |
| `chassis.continuous_cd` | true |
| `chassis.contact_monitor` | true |
| `chassis.max_contacts_reported` | 8 |
| `suspension.motion_ratio` | 1 |
| `suspension.front.wheel_radius_m` | 0.34 |
| `suspension.front.rest_length_m` | 0.28 |
| `suspension.front.spring_stiffness_n_per_m` | 6800 |
| `suspension.front.spring_derived` | (0.45 * chassis.total_mass_kg * 9.81 - preload_force_n) / (0.26 * rest_length_m) |
| `suspension.front.preload_force_n` | 300 |
| `suspension.front.damper_compression_ns_per_m` | 519 |
| `suspension.front.damper_rebound_ns_per_m` | 890 |
| `suspension.front.damper_derived` | c_crit = 2*sqrt(k*m_corner) = 1484; comp at zeta 0.35, reb at zeta 0.60 |
| `suspension.front.bump_stop_threshold` | 0.88 |
| `suspension.front.bump_stop_stiffness_n_per_m` | 141000 |
| `suspension.front.bump_stop_derived` | (6939 N drop target - 300 - 6800*0.28) / (0.12 * 0.28) |
| `suspension.front.max_suspension_force_n` | 9000 |
| `suspension.front.static_sag_fraction` | 0.26 |
| `suspension.rear.wheel_radius_m` | 0.32 |
| `suspension.rear.rest_length_m` | 0.3 |
| `suspension.rear.spring_stiffness_n_per_m` | 5000 |
| `suspension.rear.spring_derived` | (0.55 * chassis.total_mass_kg * 9.81 - preload_force_n) / (0.28 * rest_length_m) |
| `suspension.rear.preload_force_n` | 550 |
| `suspension.rear.damper_compression_ns_per_m` | 492 |
| `suspension.rear.damper_rebound_ns_per_m` | 844 |
| `suspension.rear.damper_derived` | c_crit = 1407; comp at zeta 0.35, reb at zeta 0.60 |
| `suspension.rear.bump_stop_threshold` | 0.88 |
| `suspension.rear.bump_stop_stiffness_n_per_m` | 136000 |
| `suspension.rear.bump_stop_derived` | (6939 N drop target - 550 - 5000*0.30) / (0.12 * 0.30) |
| `suspension.rear.max_suspension_force_n` | 9500 |
| `suspension.rear.static_sag_fraction` | 0.28 |
| `suspension.drop_gate.drop_height_m` | 2.2 |
| `suspension.drop_gate.impact_speed_mps` | 6.57 |
| `suspension.drop_gate.per_wheel_peak_force_n` | 6939 |
| `suspension.drop_gate.max_chassis_decel_g` | 10 |
| `suspension.drop_gate.derived` | v = sqrt(2*9.81*2.2); a = v^2/(2*travel) = 77.1 m/s^2 = 7.86 g; F = m*a/2 |
| `drivetrain.torque_model` | crank_side |
| `drivetrain.crank_torque_nm` | 55 |
| `drivetrain.crank_torque_note` | 300cc flagship. 55 Nm peak at ~7200 RPM = 41 kW at peak power. 1st gear rear-wheel torque = 55 * 3.10 * 2.6... |
| `drivetrain.crank_torque_nm_250cc` | 48 |
| `drivetrain.crank_torque_nm_125cc` | 42 |
| `drivetrain.max_engine_rpm` | 11500 |
| `drivetrain.idle_rpm` | 1650 |
| `drivetrain.stall_rpm` | 1100 |
| `drivetrain.flywheel_inertia_kgm2` | 0.045 |
| `drivetrain.primary_reduction` | 3.1 |
| `drivetrain.final_drive_ratio` | 3.85 |
| `drivetrain.gear_ratios_300cc` | 2.65, 2.05, 1.65, 1.35, 1.12, 0.95 |
| `drivetrain.gear_ratios_250cc` | 2.55, 1.98, 1.6, 1.32, 1.1, 0.94 |
| `drivetrain.gear_ratios_125cc` | 3, 2.3, 1.8, 1.45, 1.18, 0.98 |
| `drivetrain.gear_ratios_note` | Per-class ratios are load-bearing parameters, not decoration (Directive 2). The 125cc carries a taller 3.00... |
| `drivetrain.drivetrain_efficiency` | 0.88 |
| `drivetrain.throttle_curve_exponent` | 2.6 |
| `drivetrain.throttle_curve_derived` | Re-tuned for the crank-side model (Directive 2). Target: preserve 25%-travel absolute rear-wheel torque. Be... |
| `drivetrain.clutch_pop_duration_s` | 0.12 |
| `drivetrain.clutch_pop_min_rpm` | 5500 |
| `drivetrain.clutch_pop_impulse_torque_nm` | 580 |
| `drivetrain.clutch_pop_pitch_couple_nm` | 1800 |
| `drivetrain.clutch_pop_pitch_couple_derived` | Inside the corrected feasibility band [1300, 2200] Nm from the Directive 1 derivation. Lift time at 1800 Nm... |
| `drivetrain.pop_lift_duration_s` | 0.45 |
| `drivetrain.pop_lift_duration_derived` | Raised from 0.35 at v1.2. At 0.35 s the same lift needs 2153 Nm, within 2% of the clamp and with no transie... |
| `drivetrain.wheel_rotational_inertia_kgm2` | 0.85 |
| `drivetrain.front_brake_max_torque_nm` | 310 |
| `drivetrain.rear_brake_max_torque_nm` | 240 |
| `drivetrain.front_brake_bias` | 0.65 |
| `drivetrain.rear_brake_lock_threshold` | 0.85 |
| `surfaces.TACKY_LOAM.mu_longitudinal` | 1.15 |
| `surfaces.TACKY_LOAM.mu_lateral` | 1.1 |
| `surfaces.TACKY_LOAM.optimal_slip` | 0.18 |
| `surfaces.TACKY_LOAM.slip_decay` | 0.35 |
| `surfaces.TACKY_LOAM.rolling_resistance_n` | 45 |
| `surfaces.GRIPPY_GRANITE.mu_longitudinal` | 1.35 |
| `surfaces.GRIPPY_GRANITE.mu_lateral` | 1.25 |
| `surfaces.GRIPPY_GRANITE.optimal_slip` | 0.12 |
| `surfaces.GRIPPY_GRANITE.slip_decay` | 0.25 |
| `surfaces.GRIPPY_GRANITE.rolling_resistance_n` | 65 |
| `surfaces.LOOSE_SCREE.mu_longitudinal` | 0.72 |
| `surfaces.LOOSE_SCREE.mu_lateral` | 0.68 |
| `surfaces.LOOSE_SCREE.optimal_slip` | 0.1 |
| `surfaces.LOOSE_SCREE.slip_decay` | 1.45 |
| `surfaces.LOOSE_SCREE.rolling_resistance_n` | 95 |
| `surfaces.SLICK_WET_ROOTS.mu_longitudinal` | 0.52 |
| `surfaces.SLICK_WET_ROOTS.mu_lateral` | 0.34 |
| `surfaces.SLICK_WET_ROOTS.optimal_slip` | 0.06 |
| `surfaces.SLICK_WET_ROOTS.slip_decay` | 1.85 |
| `surfaces.SLICK_WET_ROOTS.rolling_resistance_n` | 20 |
| `surfaces.PACKED_DIRT.mu_longitudinal` | 0.95 |
| `surfaces.PACKED_DIRT.mu_lateral` | 0.92 |
| `surfaces.PACKED_DIRT.optimal_slip` | 0.15 |
| `surfaces.PACKED_DIRT.slip_decay` | 0.55 |
| `surfaces.PACKED_DIRT.rolling_resistance_n` | 35 |
| `surfaces.DEEP_MUD.mu_longitudinal` | 0.64 |
| `surfaces.DEEP_MUD.mu_lateral` | 0.58 |
| `surfaces.DEEP_MUD.optimal_slip` | 0.22 |
| `surfaces.DEEP_MUD.slip_decay` | 0.85 |
| `surfaces.DEEP_MUD.rolling_resistance_n` | 140 |
| `steering.steering_rake_deg` | 26.5 |
| `steering.yaw_turn_gain` | 140 |
| `steering.yaw_angular_damping` | 38 |
| `steering.lateral_tire_stiffness` | 2200 |
| `steering.pivot_slide_mu_mult` | 0.38 |
| `steering.min_steer_speed_mps` | 0.35 |
| `steering.max_front_steer_deg` | 35 |
| `camera.base_follow_distance_m` | 3.6 |
| `camera.base_height_offset_m` | 1.55 |
| `camera.look_ahead_distance_m` | 5.5 |
| `camera.yaw_deadzone_deg` | 6 |
| `camera.pitch_deadzone_deg` | 4.5 |
| `camera.lateral_deadzone_m` | 0.35 |
| `camera.position_stiffness` | 10.5 |
| `camera.yaw_follow_speed` | 4.8 |
| `camera.pitch_follow_speed` | 3.6 |
| `camera.climb_pitch_bias_deg` | -10 |
| `camera.descent_pitch_bias_deg` | -18 |
| `camera.speed_zoom_out_max_m` | 0.85 |
| `camera.fov_base_deg` | 68 |
| `camera.obstruction_probe_radius_m` | 0.25 |
| `art.tonemapper` | AgX |
| `art.tonemap_white_nits` | 0 |
| `art.exposure_bias` | 0 |
| `art.lut_size` | 32 |
| `art.bloom_threshold` | 0.85 |
| `art.bloom_cap` | 1.2 |
| `art.vignette_strength` | 0.18 |
| `art.grading_lut_count` | 3 |
| `art.lut_override_policy` | one LUT per biome, registry-driven; per-scene override is a build error |
| `art.height_fog_density_granite` | 0.0015 |
| `art.height_fog_density_forest` | 0.004 |
| `art.height_fog_density_desert` | 0.0008 |
| `art.height_fog_falloff` | 0.35 |
| `art.height_fog_max_distance_m` | 220 |
| `art.sun_elevation_deg` | 42 |
| `art.lightmap_intensity_target` | 0.85 |
| `art.readability_distance_m` | 40 |
| `art.readability_render_height_px` | 720 |
| `art.triplanar_blend_sharpness` | 4 |
| `art.trim_bleed_px` | 8 |
| `decal.max_instances_min` | 64 |
| `decal.max_instances_target` | 192 |
| `decal.max_instances_high` | 384 |
| `decal.fade_start_s` | 45 |
| `decal.fade_duration_s` | 15 |
| `decal.mud_rut_max_depth_m` | 0.05 |
| `decal.mud_rut_laps_to_max` | 4 |
| `decal.chalk_opacity_max` | 0.6 |
| `decal.chalk_edges_per_lap` | 12 |
| `decal.allocation_policy` | prewarm in loading phase; update loop may only reposition, never allocate |
| `ftue.time_to_first_pop_target_s` | 45 |
| `ftue.tutorial_screen_max_words` | 12 |
| `ftue.camera_ramp_in_s` | 6 |
| `ftue.intro_state_duration_max_s` | 8 |
| `ftue.first_trial_obstacle_count` | 1 |
| `ftue.trial_1_grade_target_deg` | 0 |
| `ftue.trial_2_grade_target_deg` | 12 |
| `ftue.trial_3_grade_target_deg` | 30 |
| `social.clip_buffer_s` | 15 |
| `social.clip_bitrate_mbps` | 8 |
| `social.clip_max_resolution_height` | 1080 |
| `social.watermark_margin_px` | 24 |
| `social.watermark_opacity` | 0.55 |
| `scoring.base_points` | 10000 |
| `scoring.time_weight` | 15 |
| `scoring.dab_penalty` | 120 |
| `scoring.crash_penalty` | 800 |
| `scoring.clean_run_bonus` | 2500 |
| `scoring.crash_roll_threshold_deg` | 78 |
| `scoring.crash_grace_duration_s` | 0.45 |
| `scoring.crash_impact_threshold_ns` | 450 |
| `scoring.checkpoint_reset_penalty_s` | 5 |
| `economy.credits_per_point` | 0.12 |
| `economy.min_credits_per_completed_trial` | 60 |
| `economy.target_hours_to_250cc` | 5, 7 |
| `economy.target_hours_to_300cc` | 12, 16 |
| `economy.target_hours_total_unlock` | 18, 22 |
| `economy.prices.bike_200_250` | 28000 |
| `economy.prices.bike_300` | 65000 |
| `economy.prices.part_tier1` | 4500 |
| `economy.prices.part_tier2` | 9000 |
| `economy.prices.part_tier3` | 16000 |
| `economy.prices.part_tier1_total` | 4500 |
| `economy.prices.part_tier2_total` | 18000 |
| `economy.prices.part_tier3_total` | 36000 |
| `quality_gates.input_latency_touch_to_visual_ms` | 50 |
| `quality_gates.input_latency_touch_to_audio_ms` | 80 |
| `quality_gates.audio_latency_visual_cue_threshold_ms` | 60 |
| `quality_gates.physics_step_ms_p95` | 5 |
| `quality_gates.frame_rate_target` | 60 |
| `quality_gates.orphan_nodes` | 0 |
| `quality_gates.static_memory_growth_bytes_10_cycles` | 1572864 |
| `quality_gates.golden_replay_position_tolerance_m` | 0.03 |
| `quality_gates.perf_regression_tolerance_fraction` | 0.15 |
| `quality_gates.cold_start_budget_s` | 3.5 |
| `quality_gates.warm_start_budget_s` | 1.5 |
| `quality_gates.friction_budget_tolerance` | 1.001 |

## A.3 Derivation and rationale notes

- **`balance_derivation.gravity_destabilising_stiffness_nm_per_rad.consequence`** — Any PD proportional gain below this value cannot hold the bike up. GDD v1.0 used 250.0 (3.9x too small). max_roll_torque 320.0 Nm caps gravity compensation at 18.4 deg of lean. The v1.0 balance loop was non-functional by construction.
- **`balance_derivation.gravity_destabilising_stiffness_nm_per_rad.derived`** — chassis.total_mass_kg * 9.81 * com_height_above_rear_contact_m
- **`balance_derivation.inertia_about_contact_line_roll_kgm2.consequence`** — Roll gains must be tuned against this, not inertia_com_roll, because the restoring moment acts at the contact patch.
- **`balance_derivation.inertia_about_contact_line_roll_kgm2.derived`** — inertia_com_roll_kgm2 + chassis.total_mass_kg * com_height_above_rear_contact_m^2
- **`balance_derivation.inertia_about_contact_line_pitch_kgm2.consequence`** — v1.1 used 118.6, which omitted the horizontal parallel-axis term (0.6525^2). Corrected at v1.2 per Directive 1. The pitch term is now 1.46x larger, which rescales the pop-couple feasibility band.
- **`balance_derivation.inertia_about_contact_line_pitch_kgm2.derived`** — inertia_com_pitch_kgm2 + chassis.total_mass_kg * (com_horizontal_offset_from_rear_contact_m^2 + com_height_above_rear_contact_m^2)
- **`balance_derivation.gravity_pitch_moment_at_level_nm.consequence`** — The moment that must be overcome to unload the front wheel. Inertia-independent, so it does not scale with the corrected band.
- **`balance_derivation.gravity_pitch_moment_at_level_nm.derived`** — chassis.total_mass_kg * 9.81 * com_horizontal_offset_from_rear_contact_m
- **`balance_derivation.static_hold_torque_at_max_lean_nm.derived`** — gravity_destabilising_stiffness_nm_per_rad * sin(radians(max_lean_angle_deg))
- **`balance_presets.assist.derived`** — Kp = 1.65 * G; wn = sqrt((Kp-G)/I_contact_roll) = 2.80 rad/s; Kd = 2*0.55*sqrt((Kp-G)*I_contact_roll) = 247.4 (zeta 0.55); clamp = 2.15 * static_hold_torque_at_max_lean
- **`balance_presets.assist.feel`** — Trackable lean setpoint. This IS an assist. Declared honestly; see 03_CONTROLS.md.
- **`balance_presets.sim.derived`** — Kp = 1.13 * G; wn = 1.27 rad/s; Kd = 2*0.70*sqrt((Kp-G)*I_contact_roll) = 142.5 (zeta 0.70)
- **`balance_presets.sim.feel`** — Barely stable. Player does the balancing. Unlock at Balance Assist slider 0.
- **`torque_budget.pitch_clamp_derived`** — 1.222 * clutch_pop_pitch_couple_nm (1800.0) = 2200.0. Directive 5 requires >= 20% headroom above maximum steady-state pop demand; 22% is provided. 2200 is also the top of the corrected feasibility band, so the clamp and the band agree.
- **`torque_budget.yaw_clamp_derived`** — Steady-state yaw demand at max lean and 3 m/s is ~100 Nm (0.719 rad/s target error * 140 Nm/(rad/s)). 300 Nm is 3x that and only reached during a tank-slapper transient.
- **`chassis.center_of_mass_note`** — SET TO ZERO BY DESIGN. The body origin IS the CoM. Geometry is authored around it. This removes the origin-vs-CoM frame ambiguity that caused the v1.0 force-offset defect.
- **`chassis.inertia_note`** — Authored about the CoM (pitch X, yaw Y, roll Z). Roll 26.0 implies r_g = 0.38 m, consistent with a rider torso 0.55 m above the contact patch. v1.0 used 14.5 (r_g = 0.28 m), physically impossible.
- **`suspension.front.spring_derived`** — (0.45 * chassis.total_mass_kg * 9.81 - preload_force_n) / (0.26 * rest_length_m)
- **`suspension.front.damper_derived`** — c_crit = 2*sqrt(k*m_corner) = 1484; comp at zeta 0.35, reb at zeta 0.60
- **`suspension.rear.spring_derived`** — (0.55 * chassis.total_mass_kg * 9.81 - preload_force_n) / (0.28 * rest_length_m)
- **`suspension.drop_gate.derived`** — v = sqrt(2*9.81*2.2); a = v^2/(2*travel) = 77.1 m/s^2 = 7.86 g; F = m*a/2
- **`drivetrain.crank_torque_note`** — 300cc flagship. 55 Nm peak at ~7200 RPM = 41 kW at peak power. 1st gear rear-wheel torque = 55 * 3.10 * 2.65 * 3.85 * 0.88 = 1530.8 Nm = 4784 N at the contact patch, which is 3.6x the granite traction limit. The bike is traction-limited in every gear below 5th, which is correct for a hard enduro machine.
- **`drivetrain.throttle_curve_derived`** — Re-tuned for the crank-side model (Directive 2). Target: preserve 25%-travel absolute rear-wheel torque. Before: 0.25^1.65 = 10.06% * 420 Nm = 42.3 Nm. After: 0.25^2.60 = 2.72% * 1530.8 Nm = 41.7 Nm (-1.4%). Non-spinning throttle travel ends where wheel torque reaches N*mu*radius: 53% on PACKED_DIRT (295.2 Nm) and 61% on GRIPPY_GRANITE (419.5 Nm). Above that the rear spins by design.
- **`drivetrain.clutch_pop_pitch_couple_derived`** — Inside the corrected feasibility band [1300, 2200] Nm from the Directive 1 derivation. Lift time at 1800 Nm = sqrt(2*0.4418*173.09/(1800-904.2)) = 0.413 s, which passes AT-WHL-01 (<= 0.6 s) with 0.19 s margin. Highest band value that passes AT-WHL-02 without loop-out.
- **`drivetrain.pop_lift_duration_derived`** — Raised from 0.35 at v1.2. At 0.35 s the same lift needs 2153 Nm, within 2% of the clamp and with no transient headroom. 0.45 s costs 0.04 s of extra airtime and buys 22% headroom. See 05_PHYSICS.md section 7.2 conflict note.
- **`drivetrain.gear_ratios_note`** — Per-class ratios are load-bearing parameters, not decoration (Directive 2). The 125cc carries a taller 3.00 1st gear to compensate for its 42 Nm crank: rear-wheel torque 1323.4 Nm = 4135 N, still 4.7x its own traction limit, so the taller gear costs nothing in tractive terms.
- **`art.lut_override_policy`** — one LUT per biome, registry-driven; per-scene override is a build error
- **`decal.allocation_policy`** — prewarm in loading phase; update loop may only reposition, never allocate


## A.4 Parameter registry

Required for every parameter added at v1.2 or later. CI fails on an unregistered new numeric parameter (`tools/lint_constants.py`).

| Parameter | Unit | Owner | Authority | Since | Note |
| --- | --- | --- | --- | --- | --- |
| `drivetrain.crank_torque_nm` | Nm | physics | HIGH | 1.2 | max_drive_torque_nm (rear wheel) |
| `drivetrain.crank_torque_nm_250cc` | Nm | physics | HIGH | 1.2 |  |
| `drivetrain.crank_torque_nm_125cc` | Nm | physics | HIGH | 1.2 |  |
| `drivetrain.gear_ratios_300cc` | ratio[] | physics | HIGH | 1.2 |  |
| `drivetrain.gear_ratios_250cc` | ratio[] | physics | HIGH | 1.2 |  |
| `drivetrain.gear_ratios_125cc` | ratio[] | physics | HIGH | 1.2 |  |
| `drivetrain.throttle_curve_exponent` | exponent | physics | HIGH | 1.0 | 1.2 (1.65 -> 2.60) |
| `drivetrain.clutch_pop_pitch_couple_nm` | Nm | physics | CRITICAL | 1.1 | 1.2 (900 -> 1800) |
| `drivetrain.pop_lift_duration_s` | s | physics | CRITICAL | 1.1 | 1.2 (0.35 -> 0.45) |
| `torque_budget.pitch_clamp_nm` | Nm | physics | HIGH | 1.2 | 1.2.1 (2400 -> 2200, Directive 14) |
| `torque_budget.roll_clamp_source` | reference | physics | HIGH | 1.2.1 | torque_budget.roll_clamp_nm (duplicate authority, removed) |
| `torque_budget.yaw_clamp_nm` | Nm | physics | HIGH | 1.2 |  |
| `suspension.motion_ratio` | ratio | physics | LOW | 1.2 |  |
| `art.tonemapper` | enum | art | HIGH | 1.2 |  |
| `art.exposure_bias` | EV | art | HIGH | 1.2 |  |
| `art.lut_size` | px cube edge | art | MEDIUM | 1.2 |  |
| `art.bloom_cap` | ratio | art | MEDIUM | 1.2 |  |
| `art.vignette_strength` | ratio | art | LOW | 1.2 |  |
| `art.height_fog_density_granite` | 1/m | art | MEDIUM | 1.2 |  |
| `art.height_fog_density_forest` | 1/m | art | MEDIUM | 1.2 |  |
| `art.height_fog_density_desert` | 1/m | art | MEDIUM | 1.2 |  |
| `art.lightmap_intensity_target` | ratio | art | MEDIUM | 1.2 |  |
| `art.readability_distance_m` | m | art | HIGH | 1.2 |  |
| `art.readability_render_height_px` | px | art | HIGH | 1.2 |  |
| `art.triplanar_blend_sharpness` | exponent | art | LOW | 1.2 |  |
| `decal.max_instances_min` | count | render | HIGH | 1.2 |  |
| `decal.max_instances_target` | count | render | HIGH | 1.2 |  |
| `decal.max_instances_high` | count | render | HIGH | 1.2 |  |
| `decal.fade_start_s` | s | render | MEDIUM | 1.2 |  |
| `decal.fade_duration_s` | s | render | MEDIUM | 1.2 |  |
| `decal.mud_rut_max_depth_m` | m | world | HIGH | 1.2 |  |
| `decal.mud_rut_laps_to_max` | laps | world | MEDIUM | 1.2 |  |
| `decal.chalk_opacity_max` | ratio | world | LOW | 1.2 |  |
| `ftue.time_to_first_pop_target_s` | s | design | CRITICAL | 1.2 |  |
| `ftue.tutorial_screen_max_words` | words | design | CRITICAL | 1.2 |  |
| `ftue.camera_ramp_in_s` | s | design | MEDIUM | 1.2 |  |
| `ftue.intro_state_duration_max_s` | s | design | MEDIUM | 1.2 |  |
| `social.clip_buffer_s` | s | render | MEDIUM | 1.2 |  |
| `social.clip_bitrate_mbps` | Mbps | render | MEDIUM | 1.2 |  |
| `social.watermark_margin_px` | px | design | LOW | 1.2 |  |
| `quality_gates.cold_start_budget_s` | s | perf | HIGH | 1.1 |  |
| `quality_gates.warm_start_budget_s` | s | perf | HIGH | 1.2 |  |
| `quality_gates.friction_budget_tolerance` | ratio | physics | MEDIUM | 1.2 |  |
| `balance_derivation.com_height_above_rear_contact_m` | m | physics | MEDIUM | 1.1 |  |
| `balance_derivation.com_horizontal_offset_from_rear_contact_m` | m | physics | MEDIUM | 1.2 |  |
| `balance_derivation.inertia_com_roll_kgm2` | kg·m² | physics | MEDIUM | 1.1 |  |
| `balance_derivation.inertia_com_pitch_kgm2` | kg·m² | physics | MEDIUM | 1.2 |  |
| `balance_derivation.gravity_destabilising_stiffness_nm_per_rad` | Nm/rad | physics | MEDIUM | 1.1 |  |
| `balance_derivation.inertia_about_contact_line_roll_kgm2` | kg·m² | physics | MEDIUM | 1.1 |  |
| `balance_derivation.inertia_about_contact_line_pitch_kgm2` | kg·m² | physics | MEDIUM | 1.2 |  |
| `balance_derivation.gravity_pitch_moment_at_level_nm` | Nm | physics | MEDIUM | 1.2 |  |
| `balance_derivation.static_hold_torque_at_max_lean_nm` | Nm | physics | MEDIUM | 1.1 |  |
| `chassis.bike_mass_kg` | kg | physics | CRITICAL | 1.0 |  |
| `chassis.rider_mass_kg` | kg | physics | CRITICAL | 1.0 |  |
| `chassis.wheelbase_m` | m | physics | HIGH | 1.2 |  |
| `chassis.total_mass_kg` | kg | physics | CRITICAL | 1.0 |  |
| `chassis.center_of_mass` | m (local vector) | physics | CRITICAL | 1.0 |  |
| `chassis.inertia_kgm2` | kg·m² (vector) | physics | CRITICAL | 1.0 |  |
| `chassis.max_contacts_reported` | count | physics | CRITICAL | 1.1 |  |
| `suspension.front.wheel_radius_m` | m | physics | HIGH | 1.0 |  |
| `suspension.front.rest_length_m` | m | physics | HIGH | 1.0 |  |
| `suspension.front.spring_stiffness_n_per_m` | N/m | physics | HIGH | 1.0 |  |
| `suspension.front.preload_force_n` | N | physics | HIGH | 1.0 |  |
| `suspension.front.damper_compression_ns_per_m` | N·s/m | physics | HIGH | 1.0 |  |
| `suspension.front.damper_rebound_ns_per_m` | N·s/m | physics | HIGH | 1.0 |  |
| `suspension.front.bump_stop_threshold` | ratio | physics | HIGH | 1.0 |  |
| `suspension.front.bump_stop_stiffness_n_per_m` | N/m | physics | HIGH | 1.0 |  |
| `suspension.front.max_suspension_force_n` | N | physics | HIGH | 1.0 |  |
| `suspension.front.static_sag_fraction` | ratio | physics | HIGH | 1.1 |  |
| `suspension.rear.wheel_radius_m` | m | physics | HIGH | 1.0 |  |
| `suspension.rear.rest_length_m` | m | physics | HIGH | 1.0 |  |
| `suspension.rear.spring_stiffness_n_per_m` | N/m | physics | HIGH | 1.0 |  |
| `suspension.rear.preload_force_n` | N | physics | HIGH | 1.0 |  |
| `suspension.rear.damper_compression_ns_per_m` | N·s/m | physics | HIGH | 1.0 |  |
| `suspension.rear.damper_rebound_ns_per_m` | N·s/m | physics | HIGH | 1.0 |  |
| `suspension.rear.bump_stop_threshold` | ratio | physics | HIGH | 1.0 |  |
| `suspension.rear.bump_stop_stiffness_n_per_m` | N/m | physics | HIGH | 1.0 |  |
| `suspension.rear.max_suspension_force_n` | N | physics | HIGH | 1.0 |  |
| `suspension.rear.static_sag_fraction` | ratio | physics | HIGH | 1.1 |  |
| `suspension.drop_gate.drop_height_m` | m | physics | HIGH | 1.1 |  |
| `suspension.drop_gate.impact_speed_mps` | m/s | physics | HIGH | 1.1 |  |
| `suspension.drop_gate.per_wheel_peak_force_n` | N | physics | HIGH | 1.1 |  |
| `suspension.drop_gate.max_chassis_decel_g` | g | physics | HIGH | 1.1 |  |
| `surfaces.TACKY_LOAM.mu_longitudinal` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.TACKY_LOAM.mu_lateral` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.TACKY_LOAM.optimal_slip` | ratio | physics | HIGH | 1.0 |  |
| `surfaces.TACKY_LOAM.slip_decay` | 1/slip | physics | HIGH | 1.0 |  |
| `surfaces.TACKY_LOAM.rolling_resistance_n` | N | physics | HIGH | 1.0 |  |
| `surfaces.GRIPPY_GRANITE.mu_longitudinal` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.GRIPPY_GRANITE.mu_lateral` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.GRIPPY_GRANITE.optimal_slip` | ratio | physics | HIGH | 1.0 |  |
| `surfaces.GRIPPY_GRANITE.slip_decay` | 1/slip | physics | HIGH | 1.0 |  |
| `surfaces.GRIPPY_GRANITE.rolling_resistance_n` | N | physics | HIGH | 1.0 |  |
| `surfaces.LOOSE_SCREE.mu_longitudinal` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.LOOSE_SCREE.mu_lateral` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.LOOSE_SCREE.optimal_slip` | ratio | physics | HIGH | 1.0 |  |
| `surfaces.LOOSE_SCREE.slip_decay` | 1/slip | physics | HIGH | 1.0 |  |
| `surfaces.LOOSE_SCREE.rolling_resistance_n` | N | physics | HIGH | 1.0 |  |
| `surfaces.SLICK_WET_ROOTS.mu_longitudinal` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.SLICK_WET_ROOTS.mu_lateral` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.SLICK_WET_ROOTS.optimal_slip` | ratio | physics | HIGH | 1.0 |  |
| `surfaces.SLICK_WET_ROOTS.slip_decay` | 1/slip | physics | HIGH | 1.0 |  |
| `surfaces.SLICK_WET_ROOTS.rolling_resistance_n` | N | physics | HIGH | 1.0 |  |
| `surfaces.PACKED_DIRT.mu_longitudinal` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.PACKED_DIRT.mu_lateral` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.PACKED_DIRT.optimal_slip` | ratio | physics | HIGH | 1.0 |  |
| `surfaces.PACKED_DIRT.slip_decay` | 1/slip | physics | HIGH | 1.0 |  |
| `surfaces.PACKED_DIRT.rolling_resistance_n` | N | physics | HIGH | 1.0 |  |
| `surfaces.DEEP_MUD.mu_longitudinal` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.DEEP_MUD.mu_lateral` | coefficient | physics | HIGH | 1.0 |  |
| `surfaces.DEEP_MUD.optimal_slip` | ratio | physics | HIGH | 1.0 |  |
| `surfaces.DEEP_MUD.slip_decay` | 1/slip | physics | HIGH | 1.0 |  |
| `surfaces.DEEP_MUD.rolling_resistance_n` | N | physics | HIGH | 1.0 |  |
| `art.bloom_threshold` | ratio | art | MEDIUM | 1.2 |  |
| `art.grading_lut_count` | count | art | MEDIUM | 1.2 |  |
| `art.height_fog_falloff` | exponent | art | MEDIUM | 1.2 |  |
| `art.height_fog_max_distance_m` | m | art | MEDIUM | 1.2 |  |
| `art.sun_elevation_deg` | deg | art | MEDIUM | 1.2 |  |
| `art.tonemap_white_nits` | nits | art | MEDIUM | 1.2 |  |
| `art.trim_bleed_px` | px | art | MEDIUM | 1.2 |  |
| `balance_presets.assist.lean_sensitivity` | Nm/rad | physics | CRITICAL | 1.1 |  |
| `balance_presets.assist.max_roll_torque` | Nm | physics | CRITICAL | 1.1 |  |
| `balance_presets.assist.stabilization_damping` | N·s/rad | physics | CRITICAL | 1.1 |  |
| `balance_presets.sim.lean_sensitivity` | Nm/rad | physics | CRITICAL | 1.1 |  |
| `balance_presets.sim.max_roll_torque` | Nm | physics | CRITICAL | 1.1 |  |
| `balance_presets.sim.stabilization_damping` | N·s/rad | physics | CRITICAL | 1.1 |  |
| `camera.base_follow_distance_m` | m | camera | MEDIUM | 1.0 |  |
| `camera.base_height_offset_m` | m | camera | MEDIUM | 1.0 |  |
| `camera.climb_pitch_bias_deg` | deg | camera | MEDIUM | 1.0 |  |
| `camera.descent_pitch_bias_deg` | deg | camera | MEDIUM | 1.0 |  |
| `camera.fov_base_deg` | deg | camera | MEDIUM | 1.0 |  |
| `camera.lateral_deadzone_m` | m | camera | MEDIUM | 1.0 |  |
| `camera.look_ahead_distance_m` | m | camera | MEDIUM | 1.0 |  |
| `camera.obstruction_probe_radius_m` | m | camera | MEDIUM | 1.0 |  |
| `camera.pitch_deadzone_deg` | deg | camera | MEDIUM | 1.0 |  |
| `camera.pitch_follow_speed` | 1/s | camera | MEDIUM | 1.0 |  |
| `camera.position_stiffness` | 1/s | camera | MEDIUM | 1.0 |  |
| `camera.speed_zoom_out_max_m` | m | camera | MEDIUM | 1.0 |  |
| `camera.yaw_deadzone_deg` | deg | camera | MEDIUM | 1.0 |  |
| `camera.yaw_follow_speed` | 1/s | camera | MEDIUM | 1.0 |  |
| `decal.chalk_edges_per_lap` | count | render | MEDIUM | 1.2 |  |
| `drivetrain.clutch_pop_duration_s` | s | physics | HIGH | 1.0 |  |
| `drivetrain.clutch_pop_impulse_torque_nm` | Nm | physics | HIGH | 1.0 |  |
| `drivetrain.clutch_pop_min_rpm` | RPM | physics | HIGH | 1.0 |  |
| `drivetrain.drivetrain_efficiency` | ratio | physics | HIGH | 1.0 |  |
| `drivetrain.final_drive_ratio` | ratio | physics | HIGH | 1.0 |  |
| `drivetrain.flywheel_inertia_kgm2` | kg·m² | physics | HIGH | 1.0 |  |
| `drivetrain.front_brake_bias` | ratio | physics | HIGH | 1.0 |  |
| `drivetrain.front_brake_max_torque_nm` | Nm | physics | HIGH | 1.0 |  |
| `drivetrain.idle_rpm` | RPM | physics | HIGH | 1.0 |  |
| `drivetrain.max_engine_rpm` | RPM | physics | HIGH | 1.0 |  |
| `drivetrain.primary_reduction` | ratio | physics | HIGH | 1.0 |  |
| `drivetrain.rear_brake_lock_threshold` | ratio | physics | HIGH | 1.0 |  |
| `drivetrain.rear_brake_max_torque_nm` | Nm | physics | HIGH | 1.0 |  |
| `drivetrain.stall_rpm` | RPM | physics | HIGH | 1.0 |  |
| `drivetrain.wheel_rotational_inertia_kgm2` | kg·m² | physics | HIGH | 1.0 |  |
| `economy.credits_per_point` | credits/point | economy | HIGH | 1.2 |  |
| `economy.min_credits_per_completed_trial` | credits | economy | HIGH | 1.2 |  |
| `economy.prices.bike_200_250` | credits | economy | HIGH | 1.0 |  |
| `economy.prices.bike_300` | credits | economy | HIGH | 1.0 |  |
| `economy.prices.part_tier1` | credits | economy | HIGH | 1.2 |  |
| `economy.prices.part_tier1_total` | credits | economy | HIGH | 1.2 |  |
| `economy.prices.part_tier2` | credits | economy | HIGH | 1.2 |  |
| `economy.prices.part_tier2_total` | credits | economy | HIGH | 1.2 |  |
| `economy.prices.part_tier3` | credits | economy | HIGH | 1.2 |  |
| `economy.prices.part_tier3_total` | credits | economy | HIGH | 1.2 |  |
| `economy.target_hours_to_250cc` | h (range) | economy | HIGH | 1.2 |  |
| `economy.target_hours_to_300cc` | h (range) | economy | HIGH | 1.2 |  |
| `economy.target_hours_total_unlock` | h (range) | economy | HIGH | 1.2 |  |
| `ftue.first_trial_obstacle_count` | count | design | HIGH | 1.2 |  |
| `ftue.trial_1_grade_target_deg` | deg | design | HIGH | 1.2 |  |
| `ftue.trial_2_grade_target_deg` | deg | design | HIGH | 1.2 |  |
| `ftue.trial_3_grade_target_deg` | deg | design | HIGH | 1.2 |  |
| `quality_gates.audio_latency_visual_cue_threshold_ms` | ms | perf | HIGH | 1.2 |  |
| `quality_gates.frame_rate_target` | FPS | perf | HIGH | 1.1 |  |
| `quality_gates.golden_replay_position_tolerance_m` | m | perf | HIGH | 1.1 |  |
| `quality_gates.input_latency_touch_to_audio_ms` | ms | perf | HIGH | 1.1 |  |
| `quality_gates.input_latency_touch_to_visual_ms` | ms | perf | HIGH | 1.1 |  |
| `quality_gates.orphan_nodes` | count | perf | HIGH | 1.1 |  |
| `quality_gates.perf_regression_tolerance_fraction` | ratio | perf | HIGH | 1.1 |  |
| `quality_gates.physics_step_ms_p95` | ms | perf | HIGH | 1.1 |  |
| `quality_gates.static_memory_growth_bytes_10_cycles` | bytes | perf | HIGH | 1.1 |  |
| `rider_input.dab_max_speed_mps` | m/s | physics | HIGH | 1.0 |  |
| `rider_input.dab_upright_torque` | Nm | physics | HIGH | 1.0 |  |
| `rider_input.gyro_deadzone_deg` | deg | physics | HIGH | 1.0 |  |
| `rider_input.max_lean_angle_deg` | deg | physics | HIGH | 1.0 |  |
| `rider_input.pitch_damping` | N·s/rad | physics | HIGH | 1.0 |  |
| `rider_input.recenter_auto_idle_s` | s | physics | HIGH | 1.1 |  |
| `rider_input.recenter_sample_duration_s` | s | physics | HIGH | 1.1 |  |
| `rider_input.rider_mass_kg` | kg | physics | HIGH | 1.0 |  |
| `rider_input.tilt_filter_speed_high` | 1/s | physics | HIGH | 1.1 |  |
| `rider_input.tilt_filter_speed_low` | 1/s | physics | HIGH | 1.1 |  |
| `rider_input.tilt_filter_speed_threshold_mps` | m/s | physics | HIGH | 1.1 |  |
| `rider_input.tilt_full_scale_deg` | deg | physics | HIGH | 1.1 |  |
| `rider_input.touch_assist_deadzone` | ratio | physics | HIGH | 1.0 |  |
| `rider_input.touch_assist_torque_max` | Nm | physics | HIGH | 1.0 |  |
| `rider_input.weight_pitch_impulse_gain` | Nm | physics | HIGH | 1.0 |  |
| `rider_input.weight_return_rate` | units/s | physics | HIGH | 1.0 |  |
| `rider_input.weight_shift_lerp_speed` | 1/s | physics | HIGH | 1.0 |  |
| `scoring.base_points` | points | physics | HIGH | 1.0 |  |
| `scoring.checkpoint_reset_penalty_s` | s | physics | HIGH | 1.0 |  |
| `scoring.clean_run_bonus` | points | physics | HIGH | 1.0 |  |
| `scoring.crash_grace_duration_s` | s | physics | HIGH | 1.0 |  |
| `scoring.crash_impact_threshold_ns` | N·s | physics | HIGH | 1.0 |  |
| `scoring.crash_penalty` | points/crash | physics | HIGH | 1.0 |  |
| `scoring.crash_roll_threshold_deg` | deg | physics | HIGH | 1.0 |  |
| `scoring.dab_penalty` | points/dab | physics | HIGH | 1.0 |  |
| `scoring.time_weight` | points/s | physics | HIGH | 1.0 |  |
| `social.clip_max_resolution_height` | px | render | LOW | 1.2 |  |
| `social.watermark_opacity` | ratio | render | LOW | 1.2 |  |
| `steering.lateral_tire_stiffness` | N/rad | physics | HIGH | 1.0 |  |
| `steering.max_front_steer_deg` | deg | physics | HIGH | 1.3.3 |  |
| `steering.min_steer_speed_mps` | m/s | physics | HIGH | 1.0 |  |
| `steering.pivot_slide_mu_mult` | ratio | physics | HIGH | 1.0 |  |
| `steering.steering_rake_deg` | deg | physics | HIGH | 1.0 |  |
| `steering.yaw_angular_damping` | Nm·s/rad | physics | HIGH | 1.0 |  |
| `steering.yaw_turn_gain` | Nm/(rad/s) | physics | HIGH | 1.0 |  |

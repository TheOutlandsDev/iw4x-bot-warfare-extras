// Original local extension functions absent from the fingerprinted baseline.
// Reference source for review; use the patcher to integrate hooks and defaults.

bot_personality_clamp( value, min_value, max_value )
{
	if ( value < min_value )
	{
		return min_value;
	}
	
	if ( value > max_value )
	{
		return max_value;
	}
	
	return value;
}

bot_personality_add_behavior( behavior, amount )
{
	self.pers[ "bots" ][ "behavior" ][ behavior ] = bot_personality_clamp( self.pers[ "bots" ][ "behavior" ][ behavior ] + amount, 0, 100 );
}

ensure_bot_personality()
{
	if ( isdefined( self.pers[ "bots" ][ "personality_role" ] ) )
	{
		return;
	}
	
	roll = randomint( 100 );
	
	if ( roll < 10 )
	{
		role = "rookie";
	}
	else if ( roll < 32 )
	{
		role = "casual";
	}
	else if ( roll < 48 )
	{
		role = "rusher";
	}
	else if ( roll < 64 )
	{
		role = "objective";
	}
	else if ( roll < 76 )
	{
		role = "anchor";
	}
	else if ( roll < 86 )
	{
		role = "marksman";
	}
	else if ( roll < 95 )
	{
		role = "support";
	}
	else
	{
		role = "sweat";
	}
	
	self.pers[ "bots" ][ "personality_role" ] = role;
	self.pers[ "bots" ][ "personality_reaction_add" ] = 0;
	self.pers[ "bots" ][ "personality_init_add" ] = 0;
	self.pers[ "bots" ][ "personality_aim_add" ] = 0;
	self.pers[ "bots" ][ "personality_offset_add" ] = 0;
	self.pers[ "bots" ][ "personality_offset_time_add" ] = 0;
	self.pers[ "bots" ][ "personality_bone_add" ] = 0;
	self.pers[ "bots" ][ "personality_shoot_add" ] = 0;
	self.pers[ "bots" ][ "personality_remember_add" ] = 0;
	self.pers[ "bots" ][ "personality_dist_add" ] = 0;
	self.pers[ "bots" ][ "personality_help_add" ] = 0;
	self.pers[ "bots" ][ "personality_strafe_add" ] = 0;
	self.pers[ "bots" ][ "personality_nade_add" ] = 0;
	self.pers[ "bots" ][ "personality_sprint_add" ] = 0;
	self.pers[ "bots" ][ "personality_camp_add" ] = 0;
	self.pers[ "bots" ][ "personality_follow_add" ] = 0;
	self.pers[ "bots" ][ "personality_crouch_add" ] = 0;
	self.pers[ "bots" ][ "personality_switch_add" ] = 0;
	self.pers[ "bots" ][ "personality_class_add" ] = 0;
	self.pers[ "bots" ][ "personality_jump_add" ] = 0;
	self.pers[ "bots" ][ "personality_initswitch" ] = randomintrange( 8, 18 );
	self.pers[ "bots" ][ "personality_quickscope" ] = false;
	self.pers[ "bots" ][ "personality_bones" ] = "j_spineupper,j_spineupper,j_head";
	
	switch ( role )
	{
		case "rookie":
			self.pers[ "bots" ][ "personality_reaction_add" ] = randomintrange( 350, 800 );
			self.pers[ "bots" ][ "personality_init_add" ] = randomintrange( 350, 900 );
			self.pers[ "bots" ][ "personality_aim_add" ] = randomfloatrange( 0.15, 0.35 );
			self.pers[ "bots" ][ "personality_offset_add" ] = randomfloatrange( 1.5, 3.5 );
			self.pers[ "bots" ][ "personality_offset_time_add" ] = randomfloatrange( 0.4, 1.0 );
			self.pers[ "bots" ][ "personality_bone_add" ] = randomfloatrange( 0.4, 1.2 );
			self.pers[ "bots" ][ "personality_shoot_add" ] = randomfloatrange( 0.15, 0.4 );
			self.pers[ "bots" ][ "personality_remember_add" ] = randomintrange( -1500, -250 );
			self.pers[ "bots" ][ "personality_dist_add" ] = randomintrange( -1500, -500 );
			self.pers[ "bots" ][ "personality_help_add" ] = randomintrange( -500, 0 );
			self.pers[ "bots" ][ "personality_strafe_add" ] = randomintrange( -20, 0 );
			self.pers[ "bots" ][ "personality_nade_add" ] = randomintrange( -20, -5 );
			self.pers[ "bots" ][ "personality_sprint_add" ] = randomintrange( -15, 0 );
			self.pers[ "bots" ][ "personality_camp_add" ] = randomintrange( 5, 18 );
			self.pers[ "bots" ][ "personality_follow_add" ] = randomintrange( -10, 5 );
			self.pers[ "bots" ][ "personality_crouch_add" ] = randomintrange( 10, 30 );
			self.pers[ "bots" ][ "personality_switch_add" ] = randomintrange( -5, 5 );
			self.pers[ "bots" ][ "personality_class_add" ] = randomintrange( 5, 15 );
			self.pers[ "bots" ][ "personality_jump_add" ] = randomintrange( -60, -20 );
			self.pers[ "bots" ][ "personality_initswitch" ] = randomintrange( 4, 12 );
			self.pers[ "bots" ][ "personality_bones" ] = "j_spineupper,j_spineupper,j_ankle_le,j_ankle_ri";
			break;
		
		case "casual":
			self.pers[ "bots" ][ "personality_reaction_add" ] = randomintrange( 180, 420 );
			self.pers[ "bots" ][ "personality_init_add" ] = randomintrange( 200, 500 );
			self.pers[ "bots" ][ "personality_aim_add" ] = randomfloatrange( 0.08, 0.18 );
			self.pers[ "bots" ][ "personality_offset_add" ] = randomfloatrange( 0.6, 1.6 );
			self.pers[ "bots" ][ "personality_offset_time_add" ] = randomfloatrange( 0.2, 0.6 );
			self.pers[ "bots" ][ "personality_bone_add" ] = randomfloatrange( 0.15, 0.6 );
			self.pers[ "bots" ][ "personality_shoot_add" ] = randomfloatrange( 0.08, 0.22 );
			self.pers[ "bots" ][ "personality_remember_add" ] = randomintrange( -500, 500 );
			self.pers[ "bots" ][ "personality_dist_add" ] = randomintrange( -500, 1000 );
			self.pers[ "bots" ][ "personality_help_add" ] = randomintrange( -250, 250 );
			self.pers[ "bots" ][ "personality_strafe_add" ] = randomintrange( -5, 12 );
			self.pers[ "bots" ][ "personality_nade_add" ] = randomintrange( -5, 10 );
			self.pers[ "bots" ][ "personality_sprint_add" ] = randomintrange( -5, 12 );
			self.pers[ "bots" ][ "personality_camp_add" ] = randomintrange( -5, 15 );
			self.pers[ "bots" ][ "personality_follow_add" ] = randomintrange( -5, 15 );
			self.pers[ "bots" ][ "personality_crouch_add" ] = randomintrange( -5, 15 );
			self.pers[ "bots" ][ "personality_switch_add" ] = randomintrange( 0, 12 );
			self.pers[ "bots" ][ "personality_class_add" ] = randomintrange( 0, 8 );
			self.pers[ "bots" ][ "personality_jump_add" ] = randomintrange( -10, 10 );
			break;
		
		case "rusher":
			self.pers[ "bots" ][ "personality_reaction_add" ] = randomintrange( 120, 280 );
			self.pers[ "bots" ][ "personality_init_add" ] = randomintrange( 100, 350 );
			self.pers[ "bots" ][ "personality_aim_add" ] = randomfloatrange( 0.04, 0.12 );
			self.pers[ "bots" ][ "personality_offset_add" ] = randomfloatrange( 0.3, 1.0 );
			self.pers[ "bots" ][ "personality_offset_time_add" ] = randomfloatrange( 0.1, 0.35 );
			self.pers[ "bots" ][ "personality_bone_add" ] = randomfloatrange( 0.05, 0.35 );
			self.pers[ "bots" ][ "personality_shoot_add" ] = randomfloatrange( 0.03, 0.12 );
			self.pers[ "bots" ][ "personality_dist_add" ] = randomintrange( -500, 500 );
			self.pers[ "bots" ][ "personality_help_add" ] = randomintrange( 0, 300 );
			self.pers[ "bots" ][ "personality_strafe_add" ] = randomintrange( 15, 30 );
			self.pers[ "bots" ][ "personality_nade_add" ] = randomintrange( 0, 15 );
			self.pers[ "bots" ][ "personality_sprint_add" ] = randomintrange( 25, 40 );
			self.pers[ "bots" ][ "personality_camp_add" ] = randomintrange( -15, 0 );
			self.pers[ "bots" ][ "personality_follow_add" ] = randomintrange( -10, 5 );
			self.pers[ "bots" ][ "personality_crouch_add" ] = randomintrange( -10, 5 );
			self.pers[ "bots" ][ "personality_switch_add" ] = randomintrange( 5, 18 );
			self.pers[ "bots" ][ "personality_jump_add" ] = randomintrange( 15, 35 );
			self.pers[ "bots" ][ "personality_initswitch" ] = randomintrange( 12, 24 );
			self.pers[ "bots" ][ "personality_bones" ] = "j_spineupper,j_head";
			break;
		
		case "objective":
			self.pers[ "bots" ][ "personality_reaction_add" ] = randomintrange( 150, 320 );
			self.pers[ "bots" ][ "personality_init_add" ] = randomintrange( 150, 400 );
			self.pers[ "bots" ][ "personality_aim_add" ] = randomfloatrange( 0.06, 0.14 );
			self.pers[ "bots" ][ "personality_offset_add" ] = randomfloatrange( 0.5, 1.2 );
			self.pers[ "bots" ][ "personality_offset_time_add" ] = randomfloatrange( 0.2, 0.5 );
			self.pers[ "bots" ][ "personality_bone_add" ] = randomfloatrange( 0.1, 0.45 );
			self.pers[ "bots" ][ "personality_shoot_add" ] = randomfloatrange( 0.05, 0.15 );
			self.pers[ "bots" ][ "personality_dist_add" ] = randomintrange( 0, 1000 );
			self.pers[ "bots" ][ "personality_help_add" ] = randomintrange( 500, 1500 );
			self.pers[ "bots" ][ "personality_strafe_add" ] = randomintrange( 0, 15 );
			self.pers[ "bots" ][ "personality_nade_add" ] = randomintrange( 10, 25 );
			self.pers[ "bots" ][ "personality_sprint_add" ] = randomintrange( 10, 25 );
			self.pers[ "bots" ][ "personality_camp_add" ] = randomintrange( 0, 10 );
			self.pers[ "bots" ][ "personality_follow_add" ] = randomintrange( 15, 35 );
			self.pers[ "bots" ][ "personality_crouch_add" ] = randomintrange( 0, 10 );
			self.pers[ "bots" ][ "personality_switch_add" ] = randomintrange( 5, 15 );
			self.pers[ "bots" ][ "personality_class_add" ] = randomintrange( -5, 5 );
			self.pers[ "bots" ][ "personality_jump_add" ] = randomintrange( -5, 10 );
			break;
		
		case "anchor":
			self.pers[ "bots" ][ "personality_reaction_add" ] = randomintrange( 220, 450 );
			self.pers[ "bots" ][ "personality_init_add" ] = randomintrange( 250, 550 );
			self.pers[ "bots" ][ "personality_aim_add" ] = randomfloatrange( 0.08, 0.18 );
			self.pers[ "bots" ][ "personality_offset_add" ] = randomfloatrange( 0.8, 1.8 );
			self.pers[ "bots" ][ "personality_offset_time_add" ] = randomfloatrange( 0.35, 0.8 );
			self.pers[ "bots" ][ "personality_bone_add" ] = randomfloatrange( 0.2, 0.7 );
			self.pers[ "bots" ][ "personality_shoot_add" ] = randomfloatrange( 0.08, 0.2 );
			self.pers[ "bots" ][ "personality_dist_add" ] = randomintrange( 500, 2500 );
			self.pers[ "bots" ][ "personality_help_add" ] = randomintrange( 0, 500 );
			self.pers[ "bots" ][ "personality_strafe_add" ] = randomintrange( -10, 5 );
			self.pers[ "bots" ][ "personality_nade_add" ] = randomintrange( 0, 15 );
			self.pers[ "bots" ][ "personality_sprint_add" ] = randomintrange( -25, -10 );
			self.pers[ "bots" ][ "personality_camp_add" ] = randomintrange( 30, 55 );
			self.pers[ "bots" ][ "personality_follow_add" ] = randomintrange( -15, -5 );
			self.pers[ "bots" ][ "personality_crouch_add" ] = randomintrange( 20, 40 );
			self.pers[ "bots" ][ "personality_switch_add" ] = randomintrange( -5, 5 );
			self.pers[ "bots" ][ "personality_class_add" ] = randomintrange( -5, 5 );
			self.pers[ "bots" ][ "personality_jump_add" ] = randomintrange( -30, -5 );
			break;
		
		case "marksman":
			self.pers[ "bots" ][ "personality_reaction_add" ] = randomintrange( 130, 260 );
			self.pers[ "bots" ][ "personality_init_add" ] = randomintrange( 100, 300 );
			self.pers[ "bots" ][ "personality_aim_add" ] = randomfloatrange( 0.03, 0.1 );
			self.pers[ "bots" ][ "personality_offset_add" ] = randomfloatrange( 0.2, 0.9 );
			self.pers[ "bots" ][ "personality_offset_time_add" ] = randomfloatrange( 0.15, 0.45 );
			self.pers[ "bots" ][ "personality_bone_add" ] = randomfloatrange( 0.05, 0.3 );
			self.pers[ "bots" ][ "personality_shoot_add" ] = randomfloatrange( 0.04, 0.13 );
			self.pers[ "bots" ][ "personality_dist_add" ] = randomintrange( 1500, 4000 );
			self.pers[ "bots" ][ "personality_help_add" ] = randomintrange( -250, 500 );
			self.pers[ "bots" ][ "personality_strafe_add" ] = randomintrange( -5, 10 );
			self.pers[ "bots" ][ "personality_nade_add" ] = randomintrange( -10, 5 );
			self.pers[ "bots" ][ "personality_sprint_add" ] = randomintrange( -15, 0 );
			self.pers[ "bots" ][ "personality_camp_add" ] = randomintrange( 15, 35 );
			self.pers[ "bots" ][ "personality_follow_add" ] = randomintrange( -10, 5 );
			self.pers[ "bots" ][ "personality_crouch_add" ] = randomintrange( 5, 20 );
			self.pers[ "bots" ][ "personality_switch_add" ] = randomintrange( 0, 10 );
			self.pers[ "bots" ][ "personality_class_add" ] = randomintrange( -5, 5 );
			self.pers[ "bots" ][ "personality_jump_add" ] = randomintrange( -10, 5 );
			self.pers[ "bots" ][ "personality_quickscope" ] = ( randomint( 100 ) < 35 );
			self.pers[ "bots" ][ "personality_bones" ] = "j_spineupper,j_head,j_head";
			break;
		
		case "support":
			self.pers[ "bots" ][ "personality_reaction_add" ] = randomintrange( 180, 360 );
			self.pers[ "bots" ][ "personality_init_add" ] = randomintrange( 200, 450 );
			self.pers[ "bots" ][ "personality_aim_add" ] = randomfloatrange( 0.06, 0.16 );
			self.pers[ "bots" ][ "personality_offset_add" ] = randomfloatrange( 0.6, 1.4 );
			self.pers[ "bots" ][ "personality_offset_time_add" ] = randomfloatrange( 0.2, 0.6 );
			self.pers[ "bots" ][ "personality_bone_add" ] = randomfloatrange( 0.15, 0.55 );
			self.pers[ "bots" ][ "personality_shoot_add" ] = randomfloatrange( 0.06, 0.16 );
			self.pers[ "bots" ][ "personality_dist_add" ] = randomintrange( 0, 1500 );
			self.pers[ "bots" ][ "personality_help_add" ] = randomintrange( 1200, 2500 );
			self.pers[ "bots" ][ "personality_strafe_add" ] = randomintrange( 0, 10 );
			self.pers[ "bots" ][ "personality_nade_add" ] = randomintrange( 15, 30 );
			self.pers[ "bots" ][ "personality_sprint_add" ] = randomintrange( 0, 15 );
			self.pers[ "bots" ][ "personality_camp_add" ] = randomintrange( 5, 15 );
			self.pers[ "bots" ][ "personality_follow_add" ] = randomintrange( 30, 50 );
			self.pers[ "bots" ][ "personality_crouch_add" ] = randomintrange( 0, 15 );
			self.pers[ "bots" ][ "personality_switch_add" ] = randomintrange( 10, 25 );
			self.pers[ "bots" ][ "personality_class_add" ] = randomintrange( 0, 10 );
			self.pers[ "bots" ][ "personality_jump_add" ] = randomintrange( -10, 5 );
			break;
		
		case "sweat":
			self.pers[ "bots" ][ "personality_reaction_add" ] = randomintrange( 60, 150 );
			self.pers[ "bots" ][ "personality_init_add" ] = randomintrange( 50, 180 );
			self.pers[ "bots" ][ "personality_aim_add" ] = randomfloatrange( 0.0, 0.05 );
			self.pers[ "bots" ][ "personality_offset_add" ] = randomfloatrange( 0.1, 0.6 );
			self.pers[ "bots" ][ "personality_offset_time_add" ] = randomfloatrange( 0.05, 0.2 );
			self.pers[ "bots" ][ "personality_bone_add" ] = randomfloatrange( 0.03, 0.15 );
			self.pers[ "bots" ][ "personality_shoot_add" ] = randomfloatrange( 0.0, 0.08 );
			self.pers[ "bots" ][ "personality_remember_add" ] = randomintrange( 1000, 3000 );
			self.pers[ "bots" ][ "personality_dist_add" ] = randomintrange( 500, 2000 );
			self.pers[ "bots" ][ "personality_help_add" ] = randomintrange( 500, 1500 );
			self.pers[ "bots" ][ "personality_strafe_add" ] = randomintrange( 20, 35 );
			self.pers[ "bots" ][ "personality_nade_add" ] = randomintrange( 15, 35 );
			self.pers[ "bots" ][ "personality_sprint_add" ] = randomintrange( 15, 30 );
			self.pers[ "bots" ][ "personality_camp_add" ] = randomintrange( -5, 5 );
			self.pers[ "bots" ][ "personality_follow_add" ] = randomintrange( 0, 10 );
			self.pers[ "bots" ][ "personality_crouch_add" ] = randomintrange( -5, 5 );
			self.pers[ "bots" ][ "personality_switch_add" ] = randomintrange( 5, 20 );
			self.pers[ "bots" ][ "personality_class_add" ] = randomintrange( -5, 0 );
			self.pers[ "bots" ][ "personality_jump_add" ] = randomintrange( 20, 40 );
			self.pers[ "bots" ][ "personality_initswitch" ] = randomintrange( 20, 40 );
			self.pers[ "bots" ][ "personality_quickscope" ] = ( randomint( 100 ) < 50 );
			self.pers[ "bots" ][ "personality_bones" ] = "j_spineupper,j_head,j_head";
			break;
	}
	
	if ( getdvarint( "bots_personality_debug" ) )
	{
		BotBuiltinPrintConsole( self.name + " assigned bot personality: " + role );
	}
}

apply_bot_personality()
{
	if ( getdvar( "bots_personality" ) == "" )
	{
		setdvar( "bots_personality", true );
	}
	
	if ( !getdvarint( "bots_personality" ) )
	{
		return;
	}
	
	self ensure_bot_personality();
	
	self.pers[ "bots" ][ "skill" ][ "reaction_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "reaction_time" ] + self.pers[ "bots" ][ "personality_reaction_add" ], 90, 1800 );
	self.pers[ "bots" ][ "skill" ][ "init_react_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "init_react_time" ] + self.pers[ "bots" ][ "personality_init_add" ], 120, 2200 );
	self.pers[ "bots" ][ "skill" ][ "aim_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "aim_time" ] + self.pers[ "bots" ][ "personality_aim_add" ], 0.12, 0.95 );
	self.pers[ "bots" ][ "skill" ][ "shoot_after_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "shoot_after_time" ] + self.pers[ "bots" ][ "personality_shoot_add" ], 0.05, 1.25 );
	self.pers[ "bots" ][ "skill" ][ "aim_offset_amount" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "aim_offset_amount" ] + self.pers[ "bots" ][ "personality_offset_add" ], 0.15, 5.0 );
	self.pers[ "bots" ][ "skill" ][ "aim_offset_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "aim_offset_time" ] + self.pers[ "bots" ][ "personality_offset_time_add" ], 0.1, 2.5 );
	self.pers[ "bots" ][ "skill" ][ "bone_update_interval" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "bone_update_interval" ] + self.pers[ "bots" ][ "personality_bone_add" ], 0.08, 2.5 );
	self.pers[ "bots" ][ "skill" ][ "remember_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "remember_time" ] + self.pers[ "bots" ][ "personality_remember_add" ], 500, 12000 );
	self.pers[ "bots" ][ "skill" ][ "dist_max" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "dist_max" ] + self.pers[ "bots" ][ "personality_dist_add" ], 2000, 18000 );
	self.pers[ "bots" ][ "skill" ][ "dist_start" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "dist_start" ] + ( self.pers[ "bots" ][ "personality_dist_add" ] / 2 ), 750, self.pers[ "bots" ][ "skill" ][ "dist_max" ] );
	self.pers[ "bots" ][ "skill" ][ "help_dist" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "help_dist" ] + self.pers[ "bots" ][ "personality_help_add" ], 0, 5000 );
	self.pers[ "bots" ][ "skill" ][ "bones" ] = self.pers[ "bots" ][ "personality_bones" ];
	
	self bot_personality_add_behavior( "strafe", self.pers[ "bots" ][ "personality_strafe_add" ] );
	self bot_personality_add_behavior( "nade", self.pers[ "bots" ][ "personality_nade_add" ] );
	self bot_personality_add_behavior( "sprint", self.pers[ "bots" ][ "personality_sprint_add" ] );
	self bot_personality_add_behavior( "camp", self.pers[ "bots" ][ "personality_camp_add" ] );
	self bot_personality_add_behavior( "follow", self.pers[ "bots" ][ "personality_follow_add" ] );
	self bot_personality_add_behavior( "crouch", self.pers[ "bots" ][ "personality_crouch_add" ] );
	self bot_personality_add_behavior( "switch", self.pers[ "bots" ][ "personality_switch_add" ] );
	self bot_personality_add_behavior( "class", self.pers[ "bots" ][ "personality_class_add" ] );
	self bot_personality_add_behavior( "jump", self.pers[ "bots" ][ "personality_jump_add" ] );
	
	self.pers[ "bots" ][ "behavior" ][ "initswitch" ] = bot_personality_clamp( self.pers[ "bots" ][ "personality_initswitch" ], 0, 100 );
	self.pers[ "bots" ][ "behavior" ][ "quickscope" ] = self.pers[ "bots" ][ "personality_quickscope" ];
	
	self apply_bot_learning();
	self apply_bot_ai_style();
}

apply_bot_ai_style()
{
	style = getdvar( "bots_ai_style" );
	
	if ( style != "q3arena" && !getdvarint( "bots_q3arena" ) )
	{
		return;
	}
	
	self.pers[ "bots" ][ "skill" ][ "reaction_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "reaction_time" ] - 60, 90, 1800 );
	self.pers[ "bots" ][ "skill" ][ "init_react_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "init_react_time" ] - 80, 120, 2200 );
	self.pers[ "bots" ][ "skill" ][ "aim_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "aim_time" ] - 0.04, 0.12, 0.95 );
	self.pers[ "bots" ][ "skill" ][ "aim_offset_amount" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "aim_offset_amount" ] + 0.25, 0.15, 5.5 );
	self.pers[ "bots" ][ "skill" ][ "bone_update_interval" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "bone_update_interval" ] + 0.05, 0.08, 2.5 );
	self.pers[ "bots" ][ "skill" ][ "help_dist" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "help_dist" ] + 650, 0, 5500 );
	self.pers[ "bots" ][ "skill" ][ "bones" ] = "j_spineupper,j_spineupper,j_head";
	
	self bot_personality_add_behavior( "strafe", 28 );
	self bot_personality_add_behavior( "sprint", 22 );
	self bot_personality_add_behavior( "jump", 32 );
	self bot_personality_add_behavior( "follow", 14 );
	self bot_personality_add_behavior( "nade", 8 );
	self bot_personality_add_behavior( "camp", -18 );
	self bot_personality_add_behavior( "crouch", -12 );
	self bot_personality_add_behavior( "switch", 10 );
	
	self.pers[ "bots" ][ "behavior" ][ "initswitch" ] = bot_personality_clamp( self.pers[ "bots" ][ "behavior" ][ "initswitch" ] + 14, 0, 100 );
}

bot_learning_filename()
{
	return "learning/" + getdvar( "mapname" ) + "_learn.csv";
}

bot_learning_event_filename()
{
	return "learning/" + getdvar( "mapname" ) + "_events.csv";
}

bot_learning_init_map()
{
	if ( isdefined( level.bot_learning_initialized ) )
	{
		return;
	}
	
	level.bot_learning_initialized = true;
	level.bot_learning_kills = 0;
	level.bot_learning_deaths = 0;
	level.bot_learning_damage = 0;
	level.bot_learning_stucks = 0;
	level.bot_learning_objectives = 0;
	level.bot_learning_camp_bias = 0;
	level.bot_learning_follow_bias = 0;
	level.bot_learning_nade_bias = 0;
	level.bot_learning_strafe_bias = 0;
	level.bot_learning_sprint_bias = 0;
	level.bot_learning_caution_bias = 0;
	level.bot_learning_death_x = 0;
	level.bot_learning_death_y = 0;
	level.bot_learning_death_z = 0;
	level.bot_learning_dirty = 0;
	
	if ( !getdvarint( "bots_learning_persist" ) )
	{
		return;
	}
	
	filename = bot_learning_filename();
	
	if ( !BotBuiltinFileExists( filename ) )
	{
		return;
	}
	
	res = getWaypointLinesFromFile( filename );
	
	if ( !res.lines.size )
	{
		return;
	}
	
	tokens = strtok( res.lines[ 0 ], "," );
	
	if ( tokens.size < 15 || tokens[ 0 ] != "1" )
	{
		return;
	}
	
	level.bot_learning_kills = int( tokens[ 1 ] );
	level.bot_learning_deaths = int( tokens[ 2 ] );
	level.bot_learning_damage = int( tokens[ 3 ] );
	level.bot_learning_stucks = int( tokens[ 4 ] );
	level.bot_learning_objectives = int( tokens[ 5 ] );
	level.bot_learning_camp_bias = bot_personality_clamp( int( tokens[ 6 ] ), -25, 25 );
	level.bot_learning_follow_bias = bot_personality_clamp( int( tokens[ 7 ] ), -25, 25 );
	level.bot_learning_nade_bias = bot_personality_clamp( int( tokens[ 8 ] ), -25, 25 );
	level.bot_learning_strafe_bias = bot_personality_clamp( int( tokens[ 9 ] ), -25, 25 );
	level.bot_learning_sprint_bias = bot_personality_clamp( int( tokens[ 10 ] ), -25, 25 );
	level.bot_learning_caution_bias = bot_personality_clamp( int( tokens[ 11 ] ), -25, 25 );
	level.bot_learning_death_x = int( tokens[ 12 ] );
	level.bot_learning_death_y = int( tokens[ 13 ] );
	level.bot_learning_death_z = int( tokens[ 14 ] );
	
	if ( getdvarint( "bots_learning_debug" ) )
	{
		BotBuiltinPrintConsole( "Loaded bot learning file " + filename );
	}
}

bot_learning_save_map()
{
	if ( !getdvarint( "bots_learning" ) || !getdvarint( "bots_learning_persist" ) )
	{
		return;
	}
	
	bot_learning_init_map();
	
	line = "1";
	line += "," + level.bot_learning_kills;
	line += "," + level.bot_learning_deaths;
	line += "," + level.bot_learning_damage;
	line += "," + level.bot_learning_stucks;
	line += "," + level.bot_learning_objectives;
	line += "," + level.bot_learning_camp_bias;
	line += "," + level.bot_learning_follow_bias;
	line += "," + level.bot_learning_nade_bias;
	line += "," + level.bot_learning_strafe_bias;
	line += "," + level.bot_learning_sprint_bias;
	line += "," + level.bot_learning_caution_bias;
	line += "," + level.bot_learning_death_x;
	line += "," + level.bot_learning_death_y;
	line += "," + level.bot_learning_death_z;
	
	BotBuiltinFileWrite( bot_learning_filename(), line + "\n", "write" );
	level.bot_learning_dirty = 0;
}

bot_learning_mark_dirty()
{
	level.bot_learning_dirty++;
	
	saveInterval = getdvarint( "bots_learning_save_interval" );
	
	if ( saveInterval <= 0 )
	{
		saveInterval = 8;
	}
	
	if ( level.bot_learning_dirty >= saveInterval )
	{
		bot_learning_save_map();
	}
}

bot_learning_save_watch()
{
	for ( ;; )
	{
		wait 30;
		
		if ( isdefined( level.bot_learning_dirty ) && level.bot_learning_dirty > 0 )
		{
			bot_learning_save_map();
		}
	}
}

bot_learning_start_save_watch()
{
	if ( isdefined( level.bot_learning_save_watch_started ) )
	{
		return;
	}
	
	level.bot_learning_save_watch_started = true;
	level thread bot_learning_save_watch();
}

bot_learning_log_event( kind, origin )
{
	if ( !getdvarint( "bots_learning_eventlog" ) || !getdvarint( "bots_learning_persist" ) )
	{
		return;
	}
	
	role = "unknown";
	
	if ( isdefined( self.pers[ "bots" ][ "personality_role" ] ) )
	{
		role = self.pers[ "bots" ][ "personality_role" ];
	}
	
	line = kind;
	line += "," + int( origin[ 0 ] );
	line += "," + int( origin[ 1 ] );
	line += "," + int( origin[ 2 ] );
	line += "," + role;
	line += "," + gettime();
	
	BotBuiltinFileWrite( bot_learning_event_filename(), line + "\n", "append" );
}

bot_learning_adjust_map( camp, follow, nade, strafe, sprint, caution )
{
	bot_learning_init_map();
	
	level.bot_learning_camp_bias = bot_personality_clamp( level.bot_learning_camp_bias + camp, -25, 25 );
	level.bot_learning_follow_bias = bot_personality_clamp( level.bot_learning_follow_bias + follow, -25, 25 );
	level.bot_learning_nade_bias = bot_personality_clamp( level.bot_learning_nade_bias + nade, -25, 25 );
	level.bot_learning_strafe_bias = bot_personality_clamp( level.bot_learning_strafe_bias + strafe, -25, 25 );
	level.bot_learning_sprint_bias = bot_personality_clamp( level.bot_learning_sprint_bias + sprint, -25, 25 );
	level.bot_learning_caution_bias = bot_personality_clamp( level.bot_learning_caution_bias + caution, -25, 25 );
	
	bot_learning_mark_dirty();
}

bot_learning_adjust_bot( camp, follow, nade, strafe, sprint, caution, jump )
{
	self.pers[ "bots" ][ "learning_camp_add" ] = bot_personality_clamp( self.pers[ "bots" ][ "learning_camp_add" ] + camp, -35, 35 );
	self.pers[ "bots" ][ "learning_follow_add" ] = bot_personality_clamp( self.pers[ "bots" ][ "learning_follow_add" ] + follow, -35, 35 );
	self.pers[ "bots" ][ "learning_nade_add" ] = bot_personality_clamp( self.pers[ "bots" ][ "learning_nade_add" ] + nade, -35, 35 );
	self.pers[ "bots" ][ "learning_strafe_add" ] = bot_personality_clamp( self.pers[ "bots" ][ "learning_strafe_add" ] + strafe, -35, 35 );
	self.pers[ "bots" ][ "learning_sprint_add" ] = bot_personality_clamp( self.pers[ "bots" ][ "learning_sprint_add" ] + sprint, -35, 35 );
	self.pers[ "bots" ][ "learning_caution_add" ] = bot_personality_clamp( self.pers[ "bots" ][ "learning_caution_add" ] + caution, -25, 25 );
	self.pers[ "bots" ][ "learning_jump_add" ] = bot_personality_clamp( self.pers[ "bots" ][ "learning_jump_add" ] + jump, -35, 35 );
}

init_bot_learning()
{
	bot_learning_init_map();
	bot_learning_start_save_watch();
	
	if ( isdefined( self.pers[ "bots" ][ "learning_initialized" ] ) )
	{
		return;
	}
	
	self.pers[ "bots" ][ "learning_initialized" ] = true;
	self.pers[ "bots" ][ "learning_kills" ] = 0;
	self.pers[ "bots" ][ "learning_deaths" ] = 0;
	self.pers[ "bots" ][ "learning_damage" ] = 0;
	self.pers[ "bots" ][ "learning_damage_bank" ] = 0;
	self.pers[ "bots" ][ "learning_stucks" ] = 0;
	self.pers[ "bots" ][ "learning_objectives" ] = 0;
	self.pers[ "bots" ][ "learning_life_kills" ] = 0;
	self.pers[ "bots" ][ "learning_life_damage" ] = 0;
	self.pers[ "bots" ][ "learning_camp_add" ] = 0;
	self.pers[ "bots" ][ "learning_follow_add" ] = 0;
	self.pers[ "bots" ][ "learning_nade_add" ] = 0;
	self.pers[ "bots" ][ "learning_strafe_add" ] = 0;
	self.pers[ "bots" ][ "learning_sprint_add" ] = 0;
	self.pers[ "bots" ][ "learning_caution_add" ] = 0;
	self.pers[ "bots" ][ "learning_jump_add" ] = 0;
	self.pers[ "bots" ][ "learning_spawn_time" ] = gettime();
}

bot_learning_on_spawn()
{
	if ( !getdvarint( "bots_learning" ) )
	{
		return;
	}
	
	self init_bot_learning();
	self.pers[ "bots" ][ "learning_life_kills" ] = 0;
	self.pers[ "bots" ][ "learning_life_damage" ] = 0;
	self.pers[ "bots" ][ "learning_spawn_time" ] = gettime();
}

apply_bot_learning()
{
	if ( getdvar( "bots_learning" ) == "" )
	{
		setdvar( "bots_learning", true );
	}
	
	if ( !getdvarint( "bots_learning" ) )
	{
		return;
	}
	
	self init_bot_learning();
	
	caution = level.bot_learning_caution_bias + self.pers[ "bots" ][ "learning_caution_add" ];
	
	self.pers[ "bots" ][ "skill" ][ "reaction_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "reaction_time" ] + caution * 8, 90, 2200 );
	self.pers[ "bots" ][ "skill" ][ "init_react_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "init_react_time" ] + caution * 10, 120, 2600 );
	self.pers[ "bots" ][ "skill" ][ "aim_time" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "aim_time" ] + caution * 0.006, 0.12, 1.05 );
	self.pers[ "bots" ][ "skill" ][ "aim_offset_amount" ] = bot_personality_clamp( self.pers[ "bots" ][ "skill" ][ "aim_offset_amount" ] + caution * 0.04, 0.15, 5.5 );
	
	self bot_personality_add_behavior( "camp", level.bot_learning_camp_bias + self.pers[ "bots" ][ "learning_camp_add" ] );
	self bot_personality_add_behavior( "follow", level.bot_learning_follow_bias + self.pers[ "bots" ][ "learning_follow_add" ] );
	self bot_personality_add_behavior( "nade", level.bot_learning_nade_bias + self.pers[ "bots" ][ "learning_nade_add" ] );
	self bot_personality_add_behavior( "strafe", level.bot_learning_strafe_bias + self.pers[ "bots" ][ "learning_strafe_add" ] );
	self bot_personality_add_behavior( "sprint", level.bot_learning_sprint_bias + self.pers[ "bots" ][ "learning_sprint_add" ] );
	self bot_personality_add_behavior( "jump", self.pers[ "bots" ][ "learning_jump_add" ] );
}

bot_learning_record_damage( amount )
{
	if ( !getdvarint( "bots_learning" ) )
	{
		return;
	}
	
	self init_bot_learning();
	self.pers[ "bots" ][ "learning_damage" ] += amount;
	self.pers[ "bots" ][ "learning_life_damage" ] += amount;
	self.pers[ "bots" ][ "learning_damage_bank" ] += amount;
	level.bot_learning_damage += amount;
	
	if ( self.pers[ "bots" ][ "learning_damage_bank" ] >= 400 )
	{
		self.pers[ "bots" ][ "learning_damage_bank" ] = 0;
		bot_learning_adjust_map( 0, 0, 0, 1, 0, -1 );
	}
}

bot_learning_record_kill( victim, weapon )
{
	if ( !getdvarint( "bots_learning" ) )
	{
		return;
	}
	
	self init_bot_learning();
	self.pers[ "bots" ][ "learning_kills" ]++;
	self.pers[ "bots" ][ "learning_life_kills" ]++;
	level.bot_learning_kills++;
	
	role = "unknown";
	
	if ( isdefined( self.pers[ "bots" ][ "personality_role" ] ) )
	{
		role = self.pers[ "bots" ][ "personality_role" ];
	}
	
	switch ( role )
	{
		case "rusher":
		case "sweat":
			self bot_learning_adjust_bot( -1, 0, 0, 2, 2, -1, 1 );
			bot_learning_adjust_map( 0, 0, 0, 1, 1, -1 );
			break;
		
		case "anchor":
		case "marksman":
			self bot_learning_adjust_bot( 2, -1, 0, 1, -1, -1, -1 );
			bot_learning_adjust_map( 1, 0, 0, 0, 0, -1 );
			break;
		
		case "objective":
		case "support":
			self bot_learning_adjust_bot( 0, 2, 1, 0, 0, -1, 0 );
			bot_learning_adjust_map( 0, 1, 1, 0, 0, -1 );
			break;
		
		default:
			self bot_learning_adjust_bot( 0, 0, 0, 1, 0, -1, 0 );
			bot_learning_adjust_map( 0, 0, 0, 1, 0, -1 );
			break;
	}
	
	self bot_learning_log_event( "kill", self.origin );
}

bot_learning_record_death( attacker, meansOfDeath )
{
	if ( !getdvarint( "bots_learning" ) )
	{
		return;
	}
	
	self init_bot_learning();
	self.pers[ "bots" ][ "learning_deaths" ]++;
	level.bot_learning_deaths++;
	
	lifeTime = gettime() - self.pers[ "bots" ][ "learning_spawn_time" ];
	camp = 3;
	follow = 2;
	nade = 0;
	strafe = -1;
	sprint = -2;
	caution = 2;
	jump = -1;
	
	if ( lifeTime < 10000 )
	{
		camp += 5;
		follow += 3;
		strafe -= 2;
		sprint -= 4;
		caution += 4;
		jump -= 3;
	}
	
	if ( issubstr( meansOfDeath, "GRENADE" ) || issubstr( meansOfDeath, "PROJECTILE" ) || issubstr( meansOfDeath, "EXPLOSIVE" ) )
	{
		follow += 1;
		caution += 1;
		jump -= 1;
	}
	
	self bot_learning_adjust_bot( camp, follow, nade, strafe, sprint, caution, jump );
	bot_learning_adjust_map( 1, 1, 0, -1, -1, 1 );
	
	count = level.bot_learning_deaths;
	level.bot_learning_death_x = int( ( level.bot_learning_death_x * ( count - 1 ) + self.origin[ 0 ] ) / count );
	level.bot_learning_death_y = int( ( level.bot_learning_death_y * ( count - 1 ) + self.origin[ 1 ] ) / count );
	level.bot_learning_death_z = int( ( level.bot_learning_death_z * ( count - 1 ) + self.origin[ 2 ] ) / count );
	
	self bot_learning_log_event( "death", self.origin );
	
	if ( getdvarint( "bots_learning_debug" ) )
	{
		role = "unknown";
		
		if ( isdefined( self.pers[ "bots" ][ "personality_role" ] ) )
		{
			role = self.pers[ "bots" ][ "personality_role" ];
		}
		
		BotBuiltinPrintConsole( self.name + " learned from death. role=" + role );
	}
}

bot_learning_record_stuck()
{
	if ( !getdvarint( "bots_learning" ) )
	{
		return;
	}
	
	self init_bot_learning();
	self.pers[ "bots" ][ "learning_stucks" ]++;
	level.bot_learning_stucks++;
	self bot_learning_adjust_bot( 2, 2, 0, -1, -2, 1, -2 );
	bot_learning_adjust_map( 1, 1, 0, -1, -1, 1 );
	self bot_learning_log_event( "stuck", self.origin );
}

bot_learning_is_objective_event( msg )
{
	if ( msg == "dom" || msg == "hq" || msg == "sab" || msg == "sd" || msg == "cap" || msg == "dem" || msg == "gtnw" || msg == "oneflag" || msg == "arena" || msg == "vip" )
	{
		return true;
	}
	
	return false;
}

bot_learning_record_objective( msg )
{
	if ( !getdvarint( "bots_learning" ) )
	{
		return;
	}
	
	self init_bot_learning();
	self.pers[ "bots" ][ "learning_objectives" ]++;
	level.bot_learning_objectives++;
	self bot_learning_adjust_bot( 0, 2, 1, 0, 1, -1, 0 );
	bot_learning_adjust_map( 0, 1, 1, 0, 0, -1 );
	self bot_learning_log_event( "objective", self.origin );
}

bot_learning_event_watch()
{
	self endon( "disconnect" );
	
	for ( ;; )
	{
		self waittill( "bot_event", msg, a, b, c, d, e, f, g );
		
		if ( !getdvarint( "bots_learning" ) )
		{
			continue;
		}
		
		if ( msg == "stuck" )
		{
			self bot_learning_record_stuck();
			continue;
		}
		
		if ( self bot_learning_is_objective_event( msg ) && isdefined( a ) && a == "start" )
		{
			self bot_learning_record_objective( msg );
		}
	}
}

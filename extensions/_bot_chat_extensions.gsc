// Original local extension functions absent from the fingerprinted baseline.
// Reference source for review; use the patcher to integrate hooks and defaults.

bot_chat_is_humanized()
{
	return getdvarint( "bots_chat_humanize" ) != 0;
}

bot_chat_roll( chance, mod )
{
	if ( chance >= 100 || mod >= 100.0 )
	{
		return true;
	}
	
	return randomint( 100 ) < ( chance * mod );
}

bot_chat_random_ms( minDvar, maxDvar, defaultMin, defaultMax )
{
	minValue = getdvarfloat( minDvar );
	maxValue = getdvarfloat( maxDvar );
	
	if ( minValue <= 0 )
	{
		minValue = defaultMin;
	}
	
	if ( maxValue <= 0 )
	{
		maxValue = defaultMax;
	}
	
	minMs = int( minValue * 1000 );
	maxMs = int( maxValue * 1000 );
	
	if ( minMs < 1 )
	{
		minMs = 1;
	}
	
	if ( maxMs <= minMs )
	{
		maxMs = minMs + 1;
	}
	
	return randomintrange( minMs, maxMs );
}

bot_chat_random_seconds( minDvar, maxDvar, defaultMin, defaultMax )
{
	minValue = getdvarint( minDvar );
	maxValue = getdvarint( maxDvar );
	
	if ( minValue <= 0 )
	{
		minValue = defaultMin;
	}
	
	if ( maxValue <= 0 )
	{
		maxValue = defaultMax;
	}
	
	if ( minValue < 5 )
	{
		minValue = 5;
	}
	
	if ( maxValue <= minValue )
	{
		maxValue = minValue + 1;
	}
	
	return randomintrange( minValue, maxValue );
}

bot_chat_should_use_team()
{
	if ( !isdefined( level.teambased ) || !level.teambased )
	{
		return false;
	}
	
	return randomint( 100 ) < getdvarint( "bots_chat_team_chance" );
}

bot_chat_team_comms_enabled()
{
	return bot_chat_is_humanized() && getdvarint( "bots_chat_team_comms" ) && isdefined( level.teambased ) && level.teambased;
}

bot_chat_has_team()
{
	return isdefined( self.pers ) && isdefined( self.pers[ "team" ] ) && ( self.pers[ "team" ] == "axis" || self.pers[ "team" ] == "allies" );
}

bot_chat_claim_team_comms( force )
{
	if ( !bot_chat_has_team() )
	{
		return false;
	}
	
	now = gettime();
	lockMs = getdvarint( "bots_chat_team_comms_lock_ms" );
	
	if ( lockMs <= 0 )
	{
		lockMs = 1800;
	}
	
	if ( self.pers[ "team" ] == "axis" )
	{
		if ( !force && isdefined( level.bots_chat_team_comms_axis_time ) && level.bots_chat_team_comms_axis_time > now )
		{
			return false;
		}
		
		level.bots_chat_team_comms_axis_time = now + lockMs;
	}
	else
	{
		if ( !force && isdefined( level.bots_chat_team_comms_allies_time ) && level.bots_chat_team_comms_allies_time > now )
		{
			return false;
		}
		
		level.bots_chat_team_comms_allies_time = now + lockMs;
	}
	
	return true;
}

bot_chat_get_teammate_bot()
{
	if ( !bot_chat_has_team() )
	{
		return undefined;
	}
	
	team = self.pers[ "team" ];
	candidates = [];
	
	for ( i = 0; i < level.players.size; i++ )
	{
		player = level.players[ i ];
		
		if ( !isdefined( player ) || player getentitynumber() == self getentitynumber() )
		{
			continue;
		}
		
		if ( !player is_bot() )
		{
			continue;
		}
		
		if ( !isdefined( player.pers[ "team" ] ) || player.pers[ "team" ] != team )
		{
			continue;
		}
		
		candidates[ candidates.size ] = player;
	}
	
	if ( candidates.size <= 0 )
	{
		return undefined;
	}
	
	return candidates[ randomint( candidates.size ) ];
}

bot_chat_team_comms( kind, target, force )
{
	self endon( "disconnect" );
	
	if ( !bot_chat_team_comms_enabled() )
	{
		return;
	}
	
	if ( !isdefined( force ) )
	{
		force = false;
	}
	
	if ( !force && randomint( 100 ) >= getdvarint( "bots_chat_team_comms_chance" ) )
	{
		return;
	}
	
	if ( !bot_chat_claim_team_comms( force ) )
	{
		return;
	}
	
	message = bot_chat_build_team_callout( kind, target );
	
	if ( !isdefined( message ) || message == "" )
	{
		return;
	}
	
	if ( getdvarint( "bots_chat_team_comms_debug" ) )
	{
		println( "bot team comms: " + kind + " -> " + message );
	}
	
	wait ( randomintrange( 3, 14 ) / 10.0 );
	self BotDoChat( 100, message, true, true );
	self thread bot_chat_team_comms_ack( kind );
}

bot_chat_team_comms_ack( kind )
{
	self endon( "disconnect" );
	
	if ( randomint( 100 ) >= getdvarint( "bots_chat_team_comms_ack_chance" ) )
	{
		return;
	}
	
	wait ( randomintrange( 8, 24 ) / 10.0 );
	
	teammate = self bot_chat_get_teammate_bot();
	
	if ( !isdefined( teammate ) )
	{
		return;
	}
	
	teammate BotDoChat( 100, bot_chat_build_team_ack( kind ), true, true );
}

bot_chat_build_team_callout( kind, target )
{
	name = "";
	
	if ( isdefined( target ) && isdefined( target.name ) )
	{
		name = target.name;
	}
	
	switch ( kind )
	{
		case "start":
			switch ( randomint( 8 ) )
			{
				case 0:
					return "team, take lanes and trade";
					
				case 1:
					return "watch early rush";
					
				case 2:
					return "hold map control, dont chase";
					
				case 3:
					return "split left and mid";
					
				case 4:
					return "call streaks and flankers";
					
				case 5:
					return "play two together";
					
				case 6:
					return "first pick decides spawns";
					
				case 7:
					return "keep obj covered";
			}
			break;
			
		case "idle":
			switch ( randomint( 16 ) )
			{
				case 0:
					return "checking flank";
					
				case 1:
					return "holding mid";
					
				case 2:
					return "watch our back spawn";
					
				case 3:
					return "one lane is quiet";
					
				case 4:
					return "rotating left";
					
				case 5:
					return "need eyes on obj";
					
				case 6:
					return "cover cross";
					
				case 7:
					return "stack next push";
					
				case 8:
					return "dont all peek same angle";
					
				case 9:
					return "bait and trade here";
					
				case 10:
					return "watch top side";
					
				case 11:
					return "listen for steps";
					
				case 12:
					return "holding power spot";
					
				case 13:
					return "push after first pick";
					
				case 14:
					return "reset if spawns flip";
					
				case 15:
					return "someone cover my reload";
			}
			break;
			
		case "kill":
			switch ( randomint( 10 ) )
			{
				case 0:
					return "one down, push";
					
				case 1:
					return "got one, trade forward";
					
				case 2:
					return "pick secured";
					
				case 3:
					return "lane clear for a second";
					
				case 4:
					return "collapse now";
					
				case 5:
					return "enemy down near me";
					
				case 6:
					return "numbers up, move";
					
				case 7:
					return "good opening, take space";
					
				case 8:
					return "got " + name + ", watch revenge push";
					
				case 9:
					return "keep pressure, they are staggered";
			}
			break;
			
		case "death":
			switch ( randomint( 12 ) )
			{
				case 0:
					return "one on my body";
					
				case 1:
					return "trade me";
					
				case 2:
					return "enemy holding my lane";
					
				case 3:
					return "watch the angle that killed me";
					
				case 4:
					return name + " got me, be ready";
					
				case 5:
					return "they are pushing through";
					
				case 6:
					return "lost my lane";
					
				case 7:
					return "careful, they are posted";
					
				case 8:
					return "need help on that side";
					
				case 9:
					return "dont feed that streak";
					
				case 10:
					return "flanker got through";
					
				case 11:
					return "back up and regroup";
			}
			break;
			
		case "objective":
			switch ( randomint( 10 ) )
			{
				case 0:
					return "on objective, cover";
					
				case 1:
					return "rotate obj now";
					
				case 2:
					return "hold obj side";
					
				case 3:
					return "need two on objective";
					
				case 4:
					return "clear around obj";
					
				case 5:
					return "watch the obj flank";
					
				case 6:
					return "obj is open";
					
				case 7:
					return "playing objective, trade me";
					
				case 8:
					return "they are stacking obj";
					
				case 9:
					return "obj pressure now";
			}
			break;
			
		case "target":
			switch ( randomint( 8 ) )
			{
				case 0:
					return "heard one nearby";
					
				case 1:
					return "uav ping close";
					
				case 2:
					return "enemy close, pre-aim";
					
				case 3:
					return "contact near me";
					
				case 4:
					return "watch the red dot";
					
				case 5:
					return "one rotating behind";
					
				case 6:
					return "enemy moving through lane";
					
				case 7:
					return "check corners, contact close";
			}
			break;
			
		case "streak":
			switch ( randomint( 8 ) )
			{
				case 0:
					return "enemy streak up, spread out";
					
				case 1:
					return "shoot the streak if you can";
					
				case 2:
					return "get inside, streak overhead";
					
				case 3:
					return "stingers out";
					
				case 4:
					return "dont group under streak";
					
				case 5:
					return "streak pressure, play cover";
					
				case 6:
					return "taking down air support";
					
				case 7:
					return "keep moving, streak watching";
			}
			break;
			
		case "friendly_streak":
			switch ( randomint( 8 ) )
			{
				case 0:
					return "friendly streak up, push with it";
					
				case 1:
					return "use my streak for pressure";
					
				case 2:
					return "air support in, take lanes";
					
				case 3:
					return "streak called, move now";
					
				case 4:
					return "friendly support up, dont waste it";
					
				case 5:
					return "they should be distracted, push";
					
				case 6:
					return "map pressure is ours";
					
				case 7:
					return "play off the streak";
			}
			break;
	}
	
	return "";
}

bot_chat_build_team_ack( kind )
{
	switch ( kind )
	{
		case "death":
			switch ( randomint( 7 ) )
			{
				case 0:
					return "copy, trading";
					
				case 1:
					return "watching your body";
					
				case 2:
					return "got the angle";
					
				case 3:
					return "rotating to help";
					
				case 4:
					return "holding that lane";
					
				case 5:
					return "reset with me";
					
				case 6:
					return "ill pick it up";
			}
			break;
			
		case "objective":
			switch ( randomint( 7 ) )
			{
				case 0:
					return "covering obj";
					
				case 1:
					return "on the way";
					
				case 2:
					return "holding cross";
					
				case 3:
					return "watching flank";
					
				case 4:
					return "stacking with you";
					
				case 5:
					return "trading obj";
					
				case 6:
					return "copy, play slow";
			}
			break;
			
		case "target":
			switch ( randomint( 6 ) )
			{
				case 0:
					return "copy contact";
					
				case 1:
					return "pre-aiming";
					
				case 2:
					return "checking it";
					
				case 3:
					return "pinching";
					
				case 4:
					return "got your right";
					
				case 5:
					return "holding fire lane";
			}
			break;
	}
	
	switch ( randomint( 10 ) )
	{
		case 0:
			return "copy";
			
		case 1:
			return "roger";
			
		case 2:
			return "rotating";
			
		case 3:
			return "with you";
			
		case 4:
			return "holding";
			
		case 5:
			return "watching flank";
			
		case 6:
			return "good comm";
			
		case 7:
			return "trading";
			
		case 8:
			return "covering";
			
		case 9:
			return "moving now";
	}
	
	return "copy";
}

bot_chat_claim_player_reply( player, text )
{
	now = gettime();
	lockMs = getdvarint( "bots_chat_reply_lock_ms" );
	
	if ( lockMs <= 0 )
	{
		lockMs = 2800;
	}
	
	if ( isdefined( level.bots_chat_reply_lock_time ) && level.bots_chat_reply_lock_time > now )
	{
		return false;
	}
	
	level.bots_chat_reply_lock_time = now + lockMs;
	
	if ( getdvarint( "bots_chat_reply_memory" ) )
	{
		if ( !isdefined( player.bots_chat_messages ) )
		{
			player.bots_chat_messages = 0;
		}
		
		if ( !isdefined( player.bots_chat_heat ) )
		{
			player.bots_chat_heat = 0;
		}
		
		player.bots_chat_messages++;
		player.bots_chat_heat++;
		player.bots_chat_last_message = text;
		player.bots_chat_last_reply_time = now;
	}
	
	return true;
}

bot_chat_get_player_chat_type( text )
{
	lower = tolower( text + "" );
	
	if ( issubstr( lower, "gg" ) || issubstr( lower, "good game" ) )
	{
		return "gg";
	}
	
	if ( issubstr( lower, "lol" ) || issubstr( lower, "lmao" ) || issubstr( lower, "haha" ) || issubstr( lower, "xd" ) )
	{
		return "laugh";
	}
	
	if ( issubstr( lower, "bot" ) || issubstr( lower, "robot" ) )
	{
		return "bot";
	}
	
	if ( issubstr( lower, "camp" ) || issubstr( lower, "corner" ) )
	{
		return "camp";
	}
	
	if ( issubstr( lower, "hack" ) || issubstr( lower, "aimbot" ) || issubstr( lower, "cheat" ) || issubstr( lower, "wall" ) )
	{
		return "accuse";
	}
	
	if ( issubstr( lower, "noob" ) || issubstr( lower, "trash" ) || issubstr( lower, "bad" ) || issubstr( lower, "ez" ) || issubstr( lower, "easy" ) )
	{
		return "insult";
	}
	
	if ( issubstr( lower, "help" ) || issubstr( lower, "obj" ) || issubstr( lower, "mid" ) || issubstr( lower, "b flag" ) )
	{
		return "team";
	}
	
	if ( issubstr( lower, "hi" ) || issubstr( lower, "yo" ) || issubstr( lower, "hello" ) || issubstr( lower, "sup" ) )
	{
		return "hello";
	}
	
	return "neutral";
}

bot_chat_build_player_reply( player, text )
{
	if ( !isdefined( player ) || !isdefined( player.name ) )
	{
		return "say that again?";
	}
	
	if ( getdvarint( "bots_chat_trash_talk" ) )
	{
		return bot_chat_build_trash_reply( player, text );
	}
	
	return bot_chat_build_normal_reply( player, text );
}

bot_chat_build_normal_reply( player, text )
{
	chatType = bot_chat_get_player_chat_type( text );
	name = player.name;
	
	switch ( chatType )
	{
		case "gg":
			switch ( randomint( 4 ) )
			{
				case 0:
					return "gg";
					
				case 1:
					return "gg, run it back";
					
				case 2:
					return "good game so far";
					
				case 3:
					return "respect " + name;
			}
			break;
			
		case "team":
			switch ( randomint( 4 ) )
			{
				case 0:
					return "on it";
					
				case 1:
					return "rotating now";
					
				case 2:
					return "watch mid with me";
					
				case 3:
					return "covering obj";
			}
			break;
			
		case "hello":
			switch ( randomint( 4 ) )
			{
				case 0:
					return "yo " + name;
					
				case 1:
					return "hey";
					
				case 2:
					return "sup";
					
				case 3:
					return "welcome in";
			}
			break;
	}
	
	switch ( randomint( 10 ) )
	{
		case 0:
			return "lol";
			
		case 1:
			return "true";
			
		case 2:
			return "nah";
			
		case 3:
			return "good call";
			
		case 4:
			return "im fighting rn";
			
		case 5:
			return "one sec";
			
		case 6:
			return "focus obj";
			
		case 7:
			return "nice";
			
		case 8:
			return "same";
			
		case 9:
			return "we got this";
	}
	
	return "lol";
}

bot_chat_build_trash_reply( player, text )
{
	chatType = bot_chat_get_player_chat_type( text );
	name = player.name;
	heat = 0;
	
	if ( isdefined( player.bots_chat_heat ) )
	{
		heat = player.bots_chat_heat;
	}
	
	if ( heat >= 5 && randomint( 100 ) < 35 )
	{
		switch ( randomint( 7 ) )
		{
			case 0:
				return name + ", your chat cooldown is better than your aim";
				
			case 1:
				return "you type more shots than you land, " + name;
				
			case 2:
				return "save some confidence for the scoreboard";
				
			case 3:
				return "chat streak detected, kill streak still missing";
				
			case 4:
				return "your keyboard is carrying harder than your loadout";
				
			case 5:
				return "keep typing, my UAV needs donations";
				
			case 6:
				return "talking this much should come with recoil";
		}
	}
	
	switch ( chatType )
	{
		case "gg":
			switch ( randomint( 6 ) )
			{
				case 0:
					return "gg after I pad stats a little";
					
				case 1:
					return "already typing gg? bold move";
					
				case 2:
					return "gg, but the scoreboard still wants an apology";
					
				case 3:
					return "gg if you stop feeding streaks";
					
				case 4:
					return "gg, next map bring thumbs";
					
				case 5:
					return "gg " + name + ", almost looked planned";
			}
			break;
			
		case "laugh":
			switch ( randomint( 6 ) )
			{
				case 0:
					return "laugh now, respawn later";
					
				case 1:
					return "lol is what your aim says too";
					
				case 2:
					return "that laugh better have aim assist";
					
				case 3:
					return "funny thing is you still peeked that lane";
					
				case 4:
					return "lmao, free entertainment and free kills";
					
				case 5:
					return "keep laughing, I need the audio cue";
			}
			break;
			
		case "bot":
			switch ( randomint( 7 ) )
			{
				case 0:
					return "calling me a bot while losing angles is wild";
					
				case 1:
					return "if im a bot, update your settings";
					
				case 2:
					return "bot or not, you still lost that chall";
					
				case 3:
					return "my script has better map sense than that push";
					
				case 4:
					return "diagnosis: outplayed by local code";
					
				case 5:
					return "you are testing AI and losing to QA";
					
				case 6:
					return "beep beep, scoreboard says sit down";
			}
			break;
			
		case "camp":
			switch ( randomint( 6 ) )
			{
				case 0:
					return "camp? you keep taking the same door";
					
				case 1:
					return "thats not camping, thats you refusing to check corners";
					
				case 2:
					return "rotate once and the problem disappears";
					
				case 3:
					return "if you know where I am, win the gunfight";
					
				case 4:
					return "you fed the angle, not my fault";
					
				case 5:
					return "I moved twice, you died three times";
			}
			break;
			
		case "accuse":
			switch ( randomint( 7 ) )
			{
				case 0:
					return "hack? its called checking corners";
					
				case 1:
					return "aimbot accusation accepted, scoreboard denied";
					
				case 2:
					return "report the killcam to your ego";
					
				case 3:
					return "wallhacks? no, footsteps";
					
				case 4:
					return "cheats off, brain on";
					
				case 5:
					return "that was not hacks, that was you sprinting in a straight line";
					
				case 6:
					return "skill issue entered the chat";
			}
			break;
			
		case "insult":
			switch ( randomint( 8 ) )
			{
				case 0:
					return "ez? prove it without the chat window";
					
				case 1:
					return "trash talk unlocked, aim still locked";
					
				case 2:
					return "bold words from the respawn screen";
					
				case 3:
					return "save the noob speech for your killcam";
					
				case 4:
					return "your confidence has better tracking than your gun";
					
				case 5:
					return "type less, pre-aim more";
					
				case 6:
					return "that insult hit harder than your last mag";
					
				case 7:
					return "you brought chat energy to a gunfight";
			}
			break;
			
		case "team":
			switch ( randomint( 6 ) )
			{
				case 0:
					return "copy, try not to turn that callout into a death";
					
				case 1:
					return "on obj, cover me instead of typing";
					
				case 2:
					return "watch mid and maybe we live";
					
				case 3:
					return "rotating, keep your aim awake";
					
				case 4:
					return "good call, rare but good";
					
				case 5:
					return "ill help, but you owe me a UAV";
			}
			break;
			
		case "hello":
			switch ( randomint( 6 ) )
			{
				case 0:
					return "yo " + name + ", welcome to the blender";
					
				case 1:
					return "hey " + name + ", pick a lane to lose";
					
				case 2:
					return "sup, warm up your thumbs";
					
				case 3:
					return "hello, scoreboard is on the right";
					
				case 4:
					return "yo, dont feed streaks";
					
				case 5:
					return "welcome, first death is free";
			}
			break;
	}
	
	switch ( randomint( 18 ) )
	{
		case 0:
			return "you type like you reload: at the wrong time";
			
		case 1:
			return "chatting mid gunfight is why your scoreboard looks like that";
			
		case 2:
			return "bold words from someone feeding streaks";
			
		case 3:
			return "save some confidence for your aim";
			
		case 4:
			return "this lobby has aim assist, not chat assist";
			
		case 5:
			return "you brought a keyboard to a gunfight and still lost";
			
		case 6:
			return "your thumbs need a timeout";
			
		case 7:
			return "keep typing, I am rotating anyway";
			
		case 8:
			return "I respect the typing speed, not the route choice";
			
		case 9:
			return "that message had more recoil control than your last spray";
			
		case 10:
			return "nice paragraph, still checking the same corner";
			
		case 11:
			return "my bad, I thought you were calling out, not coping";
			
		case 12:
			return "local lobby, global embarrassment";
			
		case 13:
			return "your chat has better movement than your player";
			
		case 14:
			return "talk later, survive first";
			
		case 15:
			return "that was almost a useful comm";
			
		case 16:
			return "the chat window is not hard cover";
			
		case 17:
			return name + ", blink twice if the scoreboard hurt you";
	}
	
	return "type less, win more";
}

bot_chat_build_followup_reply( player, text )
{
	if ( !isdefined( player ) || !isdefined( player.name ) )
	{
		return "anyway, back to the match";
	}
	
	name = player.name;
	
	switch ( randomint( 12 ) )
	{
		case 0:
			return "also " + name + ", check your six";
			
		case 1:
			return "wait, did you type that from spawn?";
			
		case 2:
			return "im still thinking about that bad peek";
			
		case 3:
			return "anyway, obj is still free";
			
		case 4:
			return "second thought: rotate before typing";
			
		case 5:
			return "follow-up roast complete, resuming aim";
			
		case 6:
			return "dont worry, I clipped it in my imaginary theater mode";
			
		case 7:
			return "next lesson costs a care package";
			
		case 8:
			return "your comms are loud, your footsteps louder";
			
		case 9:
			return "I am not mad, just statistically disappointed";
			
		case 10:
			return "bring that energy to B flag";
			
		case 11:
			return "ok done typing, unlike you";
	}
	
	return "back to work";
}

bot_chat_maybe_followup_reply( player, text )
{
	self endon( "disconnect" );
	
	chance = getdvarint( "bots_chat_reply_followup_chance" );
	
	if ( chance <= 0 || randomint( 100 ) >= chance )
	{
		return;
	}
	
	now = gettime();
	
	if ( isdefined( level.bots_chat_reply_followup_time ) && level.bots_chat_reply_followup_time > now )
	{
		return;
	}
	
	level.bots_chat_reply_followup_time = now + randomintrange( 3500, 7000 );
	
	wait ( randomintrange( 25, 60 ) / 10.0 );
	
	if ( isdefined( player ) )
	{
		self BotDoChat( 100, bot_chat_build_followup_reply( player, text ), false, true );
	}
}

start_team_comms_watch()
{
	self endon( "disconnect" );
	level endon ( "game_ended" );
	
	wait randomintrange( 5, 14 );
	
	for ( ;; )
	{
		wait bot_chat_random_seconds( "bots_chat_team_comms_idle_min", "bots_chat_team_comms_idle_max", 10, 24 );
		
		if ( bot_chat_team_comms_enabled() && isreallyalive( self ) )
		{
			self thread bot_chat_team_comms( "idle", undefined, false );
		}
	}
}

bot_chat_human_startgame()
{
	self endon( "disconnect" );
	
	message = "";
	isTeam = bot_chat_should_use_team();
	
	switch ( level.gametype )
	{
		case "dom":
			switch ( randomint( 5 ) )
			{
				case 0:
					message = "im grabbing home flag";
					break;
					
				case 1:
					message = "someone watch B off spawn";
					break;
					
				case 2:
					message = "stack B early";
					break;
					
				case 3:
					message = "hold two flags and dont flip spawns";
					break;
					
				case 4:
					message = "ill play obj";
					break;
			}
			
			break;
			
		case "sd":
			switch ( randomint( 5 ) )
			{
				case 0:
					message = "slow first round";
					break;
					
				case 1:
					message = "watch the rush route";
					break;
					
				case 2:
					message = "ill check mid";
					break;
					
				case 3:
					message = "dont all stack same lane";
					break;
					
				case 4:
					message = "play picks first";
					break;
			}
			
			break;
			
		default:
			switch ( randomint( 8 ) )
			{
				case 0:
					message = "gl hf";
					break;
					
				case 1:
					message = "watch mid early";
					break;
					
				case 2:
					message = "lets get map control";
					break;
					
				case 3:
					message = "dont feed streaks";
					break;
					
				case 4:
					message = "im pushing left";
					break;
					
				case 5:
					message = "check corners, this lobby moves fast";
					break;
					
				case 6:
					message = "lets keep it clean";
					break;
					
				case 7:
					message = "ill rotate if spawns flip";
					break;
			}
			
			break;
	}
	
	self BotDoChat( 14, message, isTeam );
	self thread bot_chat_team_comms( "start", undefined, false );
}

bot_chat_human_idle()
{
	self endon( "disconnect" );
	
	message = "";
	isTeam = bot_chat_should_use_team();
	
	switch ( randomint( 26 ) )
	{
		case 0:
			message = "spawns might flip";
			break;
			
		case 1:
			message = "watch mid";
			break;
			
		case 2:
			message = "im rotating";
			break;
			
		case 3:
			message = "one more for streak";
			break;
			
		case 4:
			message = "hold this side";
			break;
			
		case 5:
			message = "they keep pushing same lane";
			break;
			
		case 6:
			message = "anyone got uav?";
			break;
			
		case 7:
			message = "i hear one close";
			break;
			
		case 8:
			message = "going around back";
			break;
			
		case 9:
			message = "need help on obj";
			break;
			
		case 10:
			message = "nice pressure";
			break;
			
		case 11:
			message = "im switching routes";
			break;
			
		case 12:
			message = "can someone shoot that streak down?";
			break;
			
		case 13:
			message = "my aim is asleep rn";
			break;
			
		case 14:
			message = "reload timing is cursed";
			break;
			
		case 15:
			message = "good cap";
			break;
			
		case 16:
			message = "cover me for a sec";
			break;
			
		case 17:
			message = "this map is chaos lol";
			break;
			
		case 18:
			message = "checking flank";
			break;
			
		case 19:
			message = "someone is posted up";
			break;
			
		case 20:
			message = "i keep spawning in the open";
			break;
			
		case 21:
			message = "good trade";
			break;
			
		case 22:
			message = "i need to slow down";
			break;
			
		case 23:
			message = "that lane is hot";
			break;
			
		case 24:
			message = "nice pick";
			break;
			
		case 25:
			message = "ggs if this keeps up";
			isTeam = false;
			break;
	}
	
	self BotDoChat( getdvarint( "bots_chat_idle_chance" ), message, isTeam );
}

bot_chat_human_kill( victim )
{
	self endon( "disconnect" );
	
	if ( !isdefined( victim ) || !isdefined( victim.name ) )
	{
		return;
	}
	
	message = "";
	isTeam = bot_chat_should_use_team();
	streak = 0;
	
	if ( isdefined( self.pers[ "cur_kill_streak" ] ) )
	{
		streak = self.pers[ "cur_kill_streak" ];
	}
	
	if ( streak >= 5 && randomint( 100 ) < 35 )
	{
		message = "im on a " + streak + ", play around me";
		isTeam = true;
	}
	else
	{
		switch ( randomint( 22 ) )
		{
			case 0:
				message = "one down";
				break;
				
			case 1:
				message = "got one";
				break;
				
			case 2:
				message = "got " + victim.name;
				break;
				
			case 3:
				message = "mid clear for a sec";
				break;
				
			case 4:
				message = "pushing after that";
				break;
				
			case 5:
				message = "that was close";
				break;
				
			case 6:
				message = "clean pick";
				break;
				
			case 7:
				message = "they keep ego challing";
				break;
				
			case 8:
				message = "good trade";
				break;
				
			case 9:
				message = "lol that worked";
				break;
				
			case 10:
				message = "watch their spawn";
				break;
				
			case 11:
				message = "rotating now";
				break;
				
			case 12:
				message = "got him off obj";
				break;
				
			case 13:
				message = "barely won that";
				break;
				
			case 14:
				message = "uav soon if i stay alive";
				break;
				
			case 15:
				message = "sorry " + victim.name + " lol";
				isTeam = false;
				break;
				
			case 16:
				message = "that lane is ours";
				break;
				
			case 17:
				message = "free pick";
				break;
				
			case 18:
				message = "holding this angle";
				break;
				
			case 19:
				message = "nice, keep pushing";
				break;
				
			case 20:
				message = "they are weak over here";
				break;
				
			case 21:
				message = "i should not have won that";
				break;
		}
	}
	
	wait ( randomintrange( 8, 26 ) / 10.0 );
	self BotDoChat( getdvarint( "bots_chat_kill_chance" ), message, isTeam );
	self thread bot_chat_team_comms( "kill", victim, false );
}

bot_chat_human_death( killer, last_ks )
{
	self endon( "disconnect" );
	
	if ( !isdefined( killer ) || !isdefined( killer.name ) )
	{
		return;
	}
	
	message = "";
	isTeam = bot_chat_should_use_team();
	deathStreak = 0;
	
	if ( isdefined( self.pers[ "cur_death_streak" ] ) )
	{
		deathStreak = self.pers[ "cur_death_streak" ];
	}
	
	if ( last_ks > 0 && randomint( 100 ) < 45 )
	{
		message = "noo lost my " + last_ks + " streak";
		isTeam = false;
	}
	else if ( deathStreak >= 4 && randomint( 100 ) < 45 )
	{
		message = "im getting farmed here, need help";
		isTeam = true;
	}
	else
	{
		switch ( randomint( 24 ) )
		{
			case 0:
				message = "nice shot " + killer.name;
				isTeam = false;
				break;
				
			case 1:
				message = "where did that come from";
				break;
				
			case 2:
				message = "one on my body";
				isTeam = true;
				break;
				
			case 3:
				message = "they are watching mid";
				isTeam = true;
				break;
				
			case 4:
				message = "spawn flipped?";
				break;
				
			case 5:
				message = "i need to stop peeking that";
				break;
				
			case 6:
				message = "someone trade that";
				isTeam = true;
				break;
				
			case 7:
				message = "caught reloading";
				break;
				
			case 8:
				message = "bad chall by me";
				break;
				
			case 9:
				message = "that angle is nasty";
				break;
				
			case 10:
				message = "he is weak";
				isTeam = true;
				break;
				
			case 11:
				message = "i got pinched";
				break;
				
			case 12:
				message = "need to slow it down";
				break;
				
			case 13:
				message = "they are holding that lane";
				isTeam = true;
				break;
				
			case 14:
				message = "lol okay then";
				isTeam = false;
				break;
				
			case 15:
				message = "lag spike? nvm";
				isTeam = false;
				break;
				
			case 16:
				message = "watch the flank";
				isTeam = true;
				break;
				
			case 17:
				message = "i ran right into that";
				break;
				
			case 18:
				message = "that was my fault";
				break;
				
			case 19:
				message = killer.name + " is posted up";
				break;
				
			case 20:
				message = "they have streaks soon";
				isTeam = true;
				break;
				
			case 21:
				message = "i spawned into pain";
				break;
				
			case 22:
				message = "good kill " + killer.name;
				isTeam = false;
				break;
				
			case 23:
				message = "reset, reset";
				isTeam = true;
				break;
		}
	}
	
	wait ( randomintrange( 9, 28 ) / 10.0 );
	self BotDoChat( getdvarint( "bots_chat_death_chance" ), message, isTeam );
	self thread bot_chat_team_comms( "death", killer, false );
}

bot_chat_human_objective( state, sub_state )
{
	self endon( "disconnect" );
	
	if ( !isdefined( state ) || !isdefined( sub_state ) )
	{
		return;
	}
	
	message = "";
	
	switch ( sub_state )
	{
		case "cap":
			if ( state == "go" )
			{
				message = "rotating obj";
			}
			else if ( state == "start" )
			{
				message = "on obj";
			}
			else if ( state == "stop" )
			{
				message = "obj done, moving";
			}
			
			break;
			
		case "defend":
			if ( state == "start" )
			{
				message = "holding obj";
			}
			else if ( state == "stop" )
			{
				message = "leaving obj";
			}
			
			break;
			
		case "plant":
			if ( state == "go" )
			{
				message = "going for plant";
			}
			else if ( state == "start" )
			{
				message = "planting, cover me";
			}
			else if ( state == "stop" )
			{
				message = "bomb planted";
			}
			
			break;
			
		case "defuse":
			if ( state == "go" )
			{
				message = "going for defuse";
			}
			else if ( state == "start" )
			{
				message = "defusing, cover";
			}
			else if ( state == "stop" )
			{
				message = "defuse done";
			}
			
			break;
			
		case "their_flag":
			if ( state == "start" )
			{
				message = "pulling their flag";
			}
			else if ( state == "stop" )
			{
				message = "flag run over";
			}
			
			break;
			
		case "my_flag":
			if ( state == "start" )
			{
				message = "they have our flag";
			}
			else if ( state == "stop" )
			{
				message = "flag is safe";
			}
			
			break;
			
		case "bomb":
			if ( state == "start" )
			{
				message = "bomb carrier needs cover";
			}
			
			break;
	}
	
	self BotDoChat( getdvarint( "bots_chat_objective_chance" ), message, true );
	self thread bot_chat_team_comms( "objective", undefined, false );
}

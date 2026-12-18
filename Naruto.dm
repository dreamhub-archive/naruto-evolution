#define WORLD_SAVE "World.sav"


var/list/Badwords = list(\
	"fag","bastard","fuck","fucker","f u c k",
	"cock","cunt","pussy","bitch","nigger","chink",
	"slut","fucking","byond://",
	"fking","fag","b!tch","nigga"," a.ss","n.igger","http://","fawk","b-otch",
	"cum","f@g","\n"," ass","shit")
var/const/allowed_characters_name = "abcdefghijklmnopqrstuvwxyz' .	"
mob/var/Password
mob/var/Logins
proc/filter__characters(var/string, var/allowed = allowed_characters_name)
	set background = 1
	if(!string || !allowed) return 0
	var/stringlen = length(string)
	var/newstring = ""
	for(var/i = 1 to stringlen)
		var/char = copytext(string, i, i+1)
		if(findtext(allowed, char)) newstring += char
		sleep(-1)
	return newstring
proc/hasSavefile(var/ckey)
	ckey=lowertext(ckey)
	var/letter = copytext(ckey,1,2)
	return fexists("Players/[letter]/[ckey].sav")
proc/uppercase(var/string, var/pos=1)
	if(!string || !pos) return
	return uppertext(copytext(string, pos, pos+1))+copytext(string, pos+1)
client/Del()
	if(Members.Find(src.ckey)) Members-=src.ckey
	..()
client/New()
	if(full)
		if(IsByondMember())
			if(Members.len<MaxMembers)
				Members++
				src<<"You've been let into the server due to your BYOND Membership. Thanks for supporting BYOND!"
				..()
				return
		src<<"Server is full."
		del(src)
		return
	..()
/*
	if(usr) return ..()
	var/mob/Login/MOB
	for(var/mob/Login/M in world) if(!M.client)
		MOB = M
		break
	if(!MOB) MOB = new
	MOB.name = src.key
	MOB.gender = src.gender
	MOB.client = src
	return MOB*/
var/full=0
var/servertype = "Official"
world
	name = "Naruto: Evolution (Orion)"
	hub= ""
	status="<font face= Times New Roman>Naruto: Evolution (Orion)"
	mob = /mob/Login
	turf=/turf/Ground/Grass
	view = 16
	loop_checks=1
	//cache_lifespan=0
	//tick_lag=1
	//icon_size=64
	proc/PlayerCount()
		set background=1
		while(world)
			sleep(600)//One minute each to check! Not .2 seconds=EPIC LAG!
			var/number=0
			for(var/mob/player/M in world)if(M.key)number++
			Players=number
			if(Players>=MaxPlayers)full=1
			else full=0
			status="<font face= Times New Roman>Naruto: Evolution ([Players]/[MaxPlayers]) Server: [global.servertype]"
proc/RepopWorld()
	set background=1
	while(world)
		sleep(600*3)
		//for(var/mob/player/M in world)if(M.client&&M.key)M.Save() Use automatic saving for EACH mob, otherwise it'll lag.
		world.Repop()
proc/AutomaticReboot()
	set background=1
	while(world)
		sleep(600*175)
		world<<"<center><b>Automatically rebooting server in 5 minutes!</b></center>"
		sleep(660*5)
		world<<"<center><b>Automatically rebooting server!</b></center>"
		world.Reboot()
proc/Advert()
	set background = 1
	while(world)
		world<<"<font color_=white><b>Don't forget to visit our <a href=http://narutoevo.freeforums.org/index.php?>forums</a></b></font>!"
		sleep(600*15)
var/MOTD
var/list/MapLoadSpawn= newlist()
var/list/Respawn= newlist()
mob/proc/MapLoadSpawn()
	for(var/turf/Spawns/StartSpot/S in world)
		if(S.Village==village)return S
mob/proc/RespawnSpawn()
	var/list/Respawns=list()
	for(var/turf/Spawns/RespawnSpot/S in world)
		if(S.Village==village)Respawns+=S
	return Respawns
mob
	var/ownkey
	var/hasownkey=0
//	return pick(MapLoadSpawn)
world
	New()
		//..()
		//world.status="<font face= Times New Roman>Ninja Adventure(Alpha Version) (TEST SERVER)"
		//spawn()
		//	TimeEffect()
		log = file("Errorlog.txt")
		spawn() RepopWorld()
		spawn() GeninExam()
		spawn() ChuuninExam()
		spawn() Advert()
		//spawn() AutomaticReboot()
		spawn(5) PlayerCount()
		spawn() HTMLlist()
		if(!fexists(WORLD_SAVE)) return
		var/savefile/F = new(WORLD_SAVE)
		if(!isnull(F["Factions"])) F["Factions"] >> Factionnames
		if(!isnull(F["Maps"])) F["Maps"] >> maps
		if(!isnull(F["SandLevel"])) F["SandLevel"] >> SandLevel
		if(!isnull(F["LeafLevel"])) F["LeafLevel"] >> LeafLevel
		if(!isnull(F["SandExp"])) F["SandExp"] >> SandExp
		if(!isnull(F["LeafExp"])) F["LeafExp"] >> LeafExp
		if(!isnull(F["SandExpmax"])) F["SandExpmax"] >> SandExpmax
		if(!isnull(F["LeafExpmax"])) F["LeafExpmax"] >> LeafExpmax
		if(!isnull(F["Expboosts"])) F["Expboosts"] >> Expboosts
		for(var/c in Factionnames)
			var/path = "Factions/[c].sav"
			var/savefile/G = new(path)
			if(!fexists(path))
				Factionnames -= c
				continue
			var/Faction/Faction
			G >> Faction
			Factions += Faction
		..()
	Del()
		for(var/a in BootedList)crban_unban(a)
		var/savefile/F = new(WORLD_SAVE)
		Factionnames = new/list()
		for(var/Faction/c in Factions)
			if(!c.name) continue
			var/path = "Factions/[c.name].sav"
			var/savefile/G = new(path)
			G << c
			Factionnames += c.name
		if(maps.len) F["Maps"] << maps
		F["Factions"] << Factionnames
		F["SandLevel"] << SandLevel
		F["LeafLevel"] << LeafLevel
		F["SandExp"] << SandExp
		F["LeafExp"] << LeafExp
		F["SandExpmax"] << SandExpmax
		F["LeafExpmax"] << LeafExpmax
		F["Expboosts"] << Expboosts
		..()
		//for(var/turf/Spawns/RespawnSpot/GS in world)
		//	Respawn.Add(GS)
		//for(var/turf/Spawns/StartSpot/GS in world)
	//		MapLoadSpawn.Add(GS)
//atom
//	movable
//		pixel_step_size=4
//		animate_movement=2
obj
	MaleParts
		UnderShade
			icon='Shade.dmi'
			icon_state="undershade"
			pixel_y=-2
			pixel_x=15
			layer=TURF_LAYER+1
client
	mouse_pointer_icon='mousepointer.dmi'
	//lazy_eye = 5
	//mouse_over_pointer='pointero.dmi'
//	Stat()
//		.=..()
		//src.overlays=0//Clears the player's overlays so the letters won't build up on top of each other.
obj/CinematicFollower
	//icon='checkbox.dmi'
	//icon_state="unchecked"
	layer=99999999999999999999999999999999999
	New(var/mob/M)
		if(!ismob(M)) return
		M.client.screen+=src
		screen_loc = "CENTER-6,CENTER"
		src.loc=locate(0,0,0)
		..()
obj/FadingHUD
	icon = 'Misc Effects.dmi'
	screen_loc = "SOUTHWEST to NORTHEAST"
	icon_state = "Fade"
	layer = 600
	name = null
	mouse_opacity=0
	New(var/client/C)
		..()
		C.screen += src
		spawn(10) del(src)
//var/dmifont/_AdobeSongStdLBold24pt_AA16/cinefont = new
mob/var/CinematicGoing
mob/player/proc
	CinematicOpening()
		var/SY=1
		var/mob/EYEBALL=new()
		EYEBALL.name="EYE"
		EYEBALL.loc=locate(101,1,17)
		EYEBALL.density=0
		EYEBALL.invisibility=1
		src.client.eye=EYEBALL
		src.client:perspective = EYE_PERSPECTIVE
//		src.client.eye=locate(101,1,17)
//		src.client:perspective = EYE_PERSPECTIVE
		src.CinematicGoing=(600)
	//	var/MX=src.XView/2
	//	var/MY=src.YView/2
		var/obj/CinematicFollower/MS=new(src)
		spawn(2)
			while(CinematicGoing)
				sleep(5)
				if(CinematicGoing==600) new/obj/FadingHUD(src.client)
				CinematicGoing-=5
				SY++
				EYEBALL.loc=locate(101,SY,17)
				src.client:perspective = EYE_PERSPECTIVE
//				if(CinematicGoing==550)cinefont.QuickText2(MS,"The Shinobi World is in great turmoil..","#fff",1)
				if(CinematicGoing==400)
					MS.overlays=null
//					cinefont.QuickText2(MS,"A great war rages, with catastrophic losses on each side.","#fff",1)
//				if(CinematicGoing==320)
					MS.overlays=null
//					cinefont.QuickText2(MS,"You have an important role to take in this battle..","#fff",1)
//				if(CinematicGoing==250)
					MS.overlays=null
//					cinefont.QuickText2(MS,"Will you rise as a shinobi to defeat evil..","#fff",1)
//				if(CinematicGoing==180)
					MS.overlays=null
//					cinefont.QuickText2(MS,"Or conquer those who stand in your way?","#fff",1)
//				if(CinematicGoing==100)
					MS.overlays=null
//					cinefont.QuickText2(MS,"That is your destiny. Choose your path.","#fff",1)
				if(CinematicGoing==12)new/obj/FadingHUD(src.client)
		while(CinematicGoing>0) sleep(1)
		src.client.eye=src
		src.client:perspective = EYE_PERSPECTIVE
		del(MS)
		del(EYEBALL)
	//	proc/QuickText(atom/A, txt, color_="#fff", outline, x=0, y=0, bottom, justify=DF_JUSTIFY_LEFT, layer=FLY_LAYER)
mob/Login
	verb/Logins()
		set hidden=1
		var/LoginID=winget(src,"titlescreen.Username","text")
		var/LoginPW=winget(src,"titlescreen.Password","text")
		LoginID=lowertext(LoginID)
		var/letter = copytext(LoginID,1,2)
		if(hasSavefile(LoginID))
			var/savefile/F = new("Players/[lowertext(letter)]/[lowertext(LoginID)].sav")
			if(!F)
				src.skalert("Invalid account path.","Invalid")
				return
			var/PasswordRight
			if(isnull(F["Password"]))
				src.skalert("No password set for this account, please try again.","Invalid")
				return
			F["Password"] >> PasswordRight
			if(!istext(PasswordRight))
				src.skalert("Error reading password.","Invalid")
				return
			if(!PasswordRight)
				src.skalert("Please enter a password.","Invalid")
				return
			if(!LoginID)
				src.skalert("Please enter an account ID.","Invalid")
				return
			if(!hasSavefile(LoginID))
				src.skalert("Invalid Account ID.","Invalid")
				return
			if(LoginPW!=PasswordRight)
				src.skalert("Invalid Password.","Invalid")
				return
			LoadCharacter(LoginID,F)
		else
			src.skalert("Invalid Account ID.","Invalid")
			return
	Login()
		..()
		spawn(5)GetScreenResolution(src)
		var/mob/EYEBALL=new()
		EYEBALL.name="EYE"
		EYEBALL.loc=locate(101,100,17)
		EYEBALL.density=0
		src.skalert("When you create your account, you won't be automatically teleported to the spawn. Please relog and log in to be teleported to the tutorial. This is to prevent spam.")
		EYEBALL.invisibility=1
		src.client.eye=EYEBALL
		src.client:perspective = EYE_PERSPECTIVE
		spawn()
			var/obj/Titlescreen/Logo/L=new(src)
			while(istype(src,/mob/Login))
				step_rand(EYEBALL)
				sleep(10)
			del(EYEBALL)
			del(L)
		src<<sound('preview.ogg')
		if(prob(50))
			winset(src, null, {"
					titlescreen.Shikamaru.is-visible="false"
						"})
		winset(src, null, {"
							Maplink.right=titlescreen;
							mainwindow.is-maximized=true
							mainwindow.UnlockChild.is-visible = "false";
							mainwindow.InvenChild.is-visible = "false";
							Stats.is-visible      = "false";
							SkillBar.is-visible      = "false";
							ChatOut.is-visible      = "false";
							ActionOutputChild.is-visible      = "false";
						"})
		winset(src, null, {"
							TitleChild.right=mapwindow;
						"})
		src.AddAdminVerbs()
		if(src)src.loc=locate(0,0,0)
		var/Ticked=0
		spawn()
			for(var/mob/player/M in world)
				if(!M.client) continue
				if(!src.client) continue
				if(M==src||M.client==client) continue
				if(M.client.address==src.client.address&&src.client.computer_id==M.client.computer_id)Ticked=1
			if(Ticked)
				src<<"You already have someone from the same computer logged in. We do not allow multikeys."
				sleep(10)
				del(src)
	/*	start:
		switch(usr.skalert("Welcome to [world.name], a newly developing Naruto game that is currently in major alpha testing. (Version 0.4 ALPHA)<br><br>[MOTD ? "Message of the Day: [MOTD]" : ""] ","Login",list("Create New","Load")))
			if("Load")
				if(!hasSavefile(ckey))
					src<<"No save file detected, forwarding to character creation."
					src<<sound(null)
					CreateCharacter()
					return
				src<<sound(null)
				LoadCharacter()
			if("Create New")
				if(hasSavefile(ckey))
					if(skalert("Are you sure?! This will delete your save file!","Confirm!",list("No","Yes"))=="Yes")
						src<<sound(null)
						CreateCharacter()
						return
					else goto start
				src<<sound(null)
				CreateCharacter()*/
	proc/LoadCharacter(var/LoginID,var/savefile/F)
		ASSERT(hasSavefile(LoginID) && src.client)
		src.loc=locate(0,0,0)
		winset(src, null, {"
							Maplink.right=mapwindow;
						"})
		for(var/obj/Titlescreen/Logo/L in src.client.screen)del(L)
		LoginID=lowertext(LoginID)
		var/letter = copytext(LoginID,1,2)
	//	var/savefile/F = new("Players/[letter]/[LoginID].sav")
		var/mob/player/M = F["mob"]
		if(!M || !typesof(M))
			alert(src, "Your savefile is corrupt.")
			fcopy("Players/[letter]/[LoginID].sav","Players/Corrupted/[LoginID].sav")
			fdel("Players/[letter]/[LoginID].sav")
			client.Command(".reconnect")
			return
		if(M.ownkey <> src.key && M.hasownkey)
			alert(src, "Your savefile is corrupt.")
			fcopy("Players/[letter]/[LoginID].sav","Players/Corrupted/[LoginID].sav")
			fdel("Players/[letter]/[LoginID].sav")
			client.Command(".reconnect")
		else
			if(!M.hasownkey)
				M.ownkey = src.key
				M.hasownkey=1
		GetScreenResolution(M)
		M.client = src.client
		//if(!isnull(F["verbs"])) M.verbs.Add(F["verbs"])
		M.verbs.Add(typesof(/mob/verb))
		M.name = M.rname
		//M.overlays -= M.overlays
		M.icon = M.ricon
		M.icon_state = M.riconstate
		M.density=1
		M.sight=0
		M.invisibility=0
		M.Move(locate(F["x"], F["y"], F["z"]))
		if(!M.loc)
			if(M.Tutorial==6) M.loc=M.MapLoadSpawn()
			else M.loc=locate(39,158,14)
		if(M.dead)
			M.density=1
			M.health=M.maxhealth
			M.chakra=M.maxchakra
			M.injutsu=0
			M.dead=0
			M.canattack=1
			M.firing=0
			M.icon_state=""
			M.wait=0
			M.rest=0
			M.dodge=0
			M.move=1
			M.swimming=0
			M.overlays=0
		M.client.eye=M
		M.client:perspective = EYE_PERSPECTIVE
		M.namecolor_="green"
		M.chatcolor_="white"
		M.RestoreOverlays()
	//	world<<"[M.rname] has logged in."
		M << output("Welcome to the game. This is currently a server for heavy testing. Please read the controls below.<br><br>A: Attack<br>S: Use weapon<br>D: Block/Special<br>1,2,3,4,5,Q,W,E: Handseals<br>Space: Execute handseals<br>Arrows: Move<br>F1 - F5: Hotslots<br>R: Recharge chakra<br>Type /help to view commands that can be spoken verbally. Enter key to talk.","actionoutput")
		if(M.key=="YasuShy"||M.key=="ForsakenHope")
			M.admin=1
			M.namecolor_="yellow"
			winset(M,"Options.ShowKage","is-visible=true")
		winset(M, "mainwindow", "is-maximized=true")
		new/obj/Screen/Bar(M)
		if(M.village=="Hidden Leaf")new/obj/Screen/LeafSymbol(M)
		if(M.village=="Hidden Sand")new/obj/Screen/SandSymbol(M)
		new/obj/Screen/WeaponSelect(M)
		new/obj/Screen/Health(M)
		new/obj/Screen/Chakra(M)
		new/obj/Screen/EXP(M)
		new/obj/HotSlots/HotSlot1(M)
		new/obj/HotSlots/HotSlot2(M)
		new/obj/HotSlots/HotSlot3(M)
		new/obj/HotSlots/HotSlot4(M)
		new/obj/HotSlots/HotSlot5(M)
		var/obj/O=new /obj/Screen/healthbar/
		var/obj/Mana=new /obj/Screen/manabar/
		M.hbar.Add(O)
		M.hbar.Add(Mana)
		for(var/obj/Screen/healthbar/HB in M.hbar)M.overlays+=HB
		for(var/obj/Screen/manabar/HB in M.hbar)M.overlays+=HB
		for(var/i in M.JutsusLearnt)if(isnull(i))del(i)
		var/Faction/c = getFaction(M.Faction)
		if(c)
			if(M.Faction == c.name)
				M.verbs += M.Factionverbs
				c.onlinemembers.Add(M)
				c.members[M.rname] = list(M.key, M.level, M.Factionrank)
				if(c.FMOTD) M<<output("Faction MOTD: <br>[c.FMOTD]</br>","actionoutput")
				M.verbs += /Faction/Generic/verb/FactionLeave
		if(M.Faction&&!getFaction(M.Faction))
			M<<"Your Faction no longer exists. You have been removed from [M.Faction]"
			M.Faction=null
			M.Factionrank=null
			M.verbs-=M.Factionverbs
			M.Factionverbs=list()
		//var/list/Jutsus=F["Jutsus"]
		//world<<Jutsus.len
		//if(!isnull(Jutsus)&&Jutsus.len)
		//	for(var/obj/Jutsus/I in Jutsus)
	//			world<<I
		//		var/obj/Jutsus/i=new I
		//		for(var/V in I.vars)
			//		if(issaved(I.vars[V])) i.vars[V] = I.vars[V]
			//	M.JutsusLearnt.Add(i)
		M.UpdateBars()
		spawn(1)M.Run()
		//spawn(1)M.lifecycle()
		M.UpdateHMB()
		M.pixel_x=-16
		M.Name(M.name)
		M.RestoreOverlays()
		M.AddAdminVerbs()
		M.UpdateSlots()
		spawn() M.WeaponryDelete()
		if(M.MuteTime) spawn() M.Muted()
		//M.px = 32 * M.x
		//M.py = 32 * M.y
		spawn() M.MedalCheck()
		src.name="[name]CLIENT"
	/*	for(var/i in M.JutsusLearnt)
			if(!ispath(i)) del(i)
		for(var/i in M.JutsusLearnt)
			if(ispath(i))
				var/obj/Jutsus/I=new i
				M.JutsusLearnt.Add(I)
				I.Owner=M*/
		if(!M.name) M.name=M.key
		winset(M, null, {"
							SkillBar.is-visible      = "true";
							ChatOut.is-visible      = "true";
							ActionOutputChild.is-visible      = "true";
							Maplink.right=mapwindow;
						"})
		M<<"Now speaking in: [M.Channel]."
		spawn(30)if(M)M.ASave()
	verb/CreateCharacter()
		set hidden=1
		if(src.client)
			var/mob/player/M = new//had to put this here because it kept freezing for the new mob ///// This screwed up A LOT of stuff, please do not do that
			M.loc=locate(0,0,0)
			src.loc=locate(0,0,0)
			M.gender = src.gender // We need to create a new player mob, otherwise the player is just a /mob, not /mob/player
			M.icon='MaleBase.dmi'
			M.verbs.Add(typesof(/mob/verb))
			M.client=src.client
			M.riconstate = M.icon_state
			M.ricon=M.icon
			M.Ryo=25
			M.ownkey = src.key
			M.hasownkey=1
			M.name = null
			M.creating=1
			GetScreenResolution(M)
			var/ck = uppercase(M.ckey, 1)
			while(M.name==null)
			//skinput2(prompt,title,initial,Number
				if(M)
					var/ZZ
					ZZ=M.skinput2("Type in a name. Names from the anime are strongly looked down upon.","Name",ck,0)
					if(M)
						M.name = ZZ
						var/leng = length(M.name)
						if(hasSavefile(M.name))
							M.skalert("The name you entered already exists.")
							M.name = null
							continue
						if((leng>20) || (leng<3))
							M.skalert("The name must be between 3 and 20 characters.")
							M.name = null
							continue
						if(uppertext(M.name) == M.name)
							M.skalert("Your name may not consist entirely of capital letters.")
							M.name = null
							continue
						if(filter__characters(M.name)!=M.name)
							M.skalert("\"[M.name]\" contains an invalid character.  Allowed characters are:\n[allowed_characters_name]")
							M.name = null
							continue
					else return
				else return
				sleep(1)
			M.Logins=lowertext(M.name)
			while(M.Password==null)
			//skinput2(prompt,title,initial,Number
				if(M)
					var/ZZ
					ZZ=M.skinput2("Please select a password for this account.","Password",0)
					if(M)
						M.Password = ZZ
						if(length(M.Password)<3)
							M.skalert("Password must have atleast 3 characters.")
							M.Password = null
							continue
					else return
				else return
				sleep(1)
			if(!istext(M.Password)) M.Password="[M.Password]"
			/*if(!M.client) return
			rename:
			if(!M) skalert("HAH
			if(!M.client) return
			M.name = M.skinput2("What will your name be?", "Name", ck)
			var/leng = length(M.name)
			if((leng>20) || (leng<3))
				M << "The name must be between 3 and 20 characters."
				M.name = null
				goto rename
			if(uppertext(M.name) == M.name)
				M << "Your name may not consist entirely of capital letters."
				M.name = null
				goto rename
			if(filter__characters(M.name)!=M.name)
				M << "\"[M.name]\" contains an invalid character.  Allowed characters are:\n[allowed_characters_name]"
				M.name = null
				goto rename*/
			if(M)
				M.name = uppercase(M.name, 1)
				M.rname = M.name
				M.overlays=0
				//M.HairStyle='Long.dmi'
				var/obj/Hair
				Hair = M.CustomInput("Hair Options","Please choose a hair.",list("Long","Short","Tied Back","Bald","Bowl Cut"))
				if(M)
					if(Hair)
						switch(Hair.name)
							if("Long") M.HairStyle='Long.dmi'
							if("Short") M.HairStyle='Short.dmi'
							if("Tied Back") M.HairStyle='Short2.dmi'
							if("Bald") M.HairStyle=null
							if("Bowl Cut") M.HairStyle='Short3.dmi'
			if(M)
				var/list/color_s=M.color_Input("Please select a hair color_.")
				if(M)
					M.Haircolor_Red=text2num(color_s[1])
					M.Haircolor_Green=text2num(color_s[2])
					M.Haircolor_Blue=text2num(color_s[3])
			if(M)
				if(M) M.Element=M.CustomInput("Element Options","Please choose your primary elemental affinity.",list("Fire","Water","Wind","Earth","Lightning"))
				if(M&&M.Element)M.Element=M.Element:name
			if(M)
				M.Specialist=M.CustomInput("Specialist Options","What area of skills would you like to specialize in?.",list("Strenght","Ninjutsu","Genjutsu","Balanced"))
				if(M&&M.Specialist)M.Specialist=M.Specialist:name
			if(M)
				if(M) M.Clan=M.CustomInput("Clan Options","What clan would you like to be born in?.",list("Aburame","Uchiha","Hyuuga","Nara","Kaguya","No Clan"))
				if(M&&M.Clan)
					M.Clan=M.Clan:name
					if(M.Clan=="No Clan")
						if(M)
							var/list/Specialties=list("Strenght","Ninjutsu","Genjutsu","Balanced")
							var/obj/K=M.CustomInput("Specialist Options","Since you are a non-clan, you get to pick a second specialty. Please choose another.",Specialties-M.Specialist)
							if(M)if(K)M.Specialist2=K.name
					if(M)
						var/obj/K=M.CustomInput("Village Options","What village would you like to be born in?.",list("Hidden Leaf","Hidden Sand","Hidden Sound"))
						if(M)if(K)M.village=K.name
			if(M)
				switch(M.Specialist2)
					if("Strenght")
						M.Strenght+=6
						M.maxStrenghtexp+=5
					if("Ninjutsu")
						M.ninjutsu+=6
						M.maxninexp+=5
					if("Genjutsu")
						M.genjutsu+=6
						M.maxgenexp+=5
					if("Balanced")
						M.Strenght+=2
						M.genjutsu+=2
						M.ninjutsu+=2
						M.maxStrenghtexp+=2
						M.maxninexp+=2
						M.maxgenexp+=2
				switch(M.Specialist)
					if("Strenght")
						M.Strenght+=6
						M.maxStrenghtexp+=6
					if("Ninjutsu")
						M.ninjutsu+=6
						M.maxninexp+=6
					if("Genjutsu")
						M.genjutsu+=6
						M.maxgenexp+=6
					if("Balanced")
						M.Strenght+=2
						M.genjutsu+=2
						M.ninjutsu+=2
						M.maxStrenghtexp+=2
						M.maxninexp+=2
						M.maxgenexp+=2
				for(var/SJ in typesof(/obj/Jutsus))
					var/obj/SJT = new SJ
					if(SJT.starterjutsu==1)
						M.JutsusLearnt.Add(SJT)
						M.JutsusLearnt.Add(SJT.type)
						M.sbought+=SJT.name
						SJT.owner=M.ckey
				M.skillpoints=1
				M.RestoreOverlays()
				for(var/obj/Titlescreen/Logo/L in M.client.screen)del(L)

				if(!M)return
				M.loc=locate(39,158,14)//M.MapLoadSpawn()
				M << output("Welcome to the game. This is currently a server for heavy testing. Please read the controls below.<br><br>A: Attack<br>S: Use weapon<br>D: Block/Special<br>1,2,3,4,5,Q,W,E: Handseals<br>Space: Execute handseals<br>Arrows: Move<br>F1 - F5: Hotslots<br>R: Recharge chakra<br>Tab: Target<br>Shift+Tab: Untarget<br>Type /help to view commands that can be spoken verbally. Enter key to talk.","actionoutput")
				if(M.key=="YasuShy"||M.key=="ForsakenHope")
					M.admin=1
					M.namecolor_="yellow"
					winset(M,"Options.ShowKage","is-visible=true")
				//	winset(M, null, {"
				//	ShowAdmin.is-visible="true";
				//	"})
			//	var/obj/Jutsus/Meteor_Punch/I=new
			//	M.JutsusLearnt.Add(I)
			//	M.JutsusLearnt.Add(I.type)
			//	I.Owner=M
			//	var/obj/Jutsus/Leaf_Whirlwind/P=new
			//	M.JutsusLearnt.Add(P)
			//	M.JutsusLearnt.Add(P.type)
			//	P.Owner=M
			//	var/obj/Jutsus/Morning_Peacock/B=new
			//	M.JutsusLearnt.Add(B)
			//	M.JutsusLearnt.Add(B.type)
			//	B.Owner=M
				//	for(var/J2 in typesof(/obj/Jutsus))
				//		var/obj/J = new J2
				//		if(J.type in M.JutsusLearnt)
				//			del(J)
				//		else
				//			M.JutsusLearnt.Add(J)
				//			M.JutsusLearnt.Add(J.type)
				//			J.Owner=M
				//			J.uses=1000
				//			J.level=4
				winset(M, "mainwindow", "is-maximized=true")
				new/obj/Screen/Bar(M)
				if(M.village == "Hidden Leaf")new/obj/Screen/LeafSymbol(M)
				if(M.village == "Hidden Sand")new/obj/Screen/SandSymbol(M)
				new/obj/Screen/WeaponSelect(M)
				new/obj/Screen/Health(M)
				new/obj/Screen/Chakra(M)
				new/obj/Screen/EXP(M)
				new/obj/HotSlots/HotSlot1(M)
				new/obj/HotSlots/HotSlot2(M)
				new/obj/HotSlots/HotSlot3(M)
				new/obj/HotSlots/HotSlot4(M)
				new/obj/HotSlots/HotSlot5(M)
				var/obj/O=new /obj/Screen/healthbar/
				var/obj/Mana=new /obj/Screen/manabar/
				M.hbar.Add(O)
				M.hbar.Add(Mana)
				for(var/obj/Screen/healthbar/HB in M.hbar)M.overlays+=HB
				for(var/obj/Screen/manabar/HB in M.hbar)M.overlays+=HB
				M.UpdateBars()
				spawn(1)if(M)M.Run()
				//spawn(1)M.lifecycle()
				if(M)
					M.UpdateHMB()
					M.Name(M.name)
					M.pixel_x=-16
					M.RestoreOverlays()
				spawn()if(M)M.WeaponryDelete()
				if(M)M.AddAdminVerbs()
				//M.px = 32 * M.x
				//M.py = 32 * M.y
				spawn()if(M)M.MedalCheck()
		//		world<<"[M.rname] has logged in for the first time."
				//M.client.eye=locate(143,38,14)
				src.name="[name]CLIENT"
				M.creating=0
				winset(M, null, {"
								SkillBar.is-visible      = "true";
								ChatOut.is-visible      = "true";
								ActionOutputChild.is-visible      = "true";
								Maplink.right=mapwindow;
							"})
				M<<"Now speaking in: [M.Channel]."
				spawn(30)if(M)M.ASave()
mob/var/tmp/Prisoner
mob/var/tmp/creating
mob/player
	//pwidth = 64
	//pheight = 30
	Logout()
		if(creating) del(src)
		for(var/obj/O in world)if(O.IsJutsuEffect==src) del(O)
		for(var/mob/M in src.puppets)del(M)
		if(src in global.genintesters)
			global.genintesters-=src
			src.loc = locate(11,69,2)
		if(Chuunins.Find(src))
			Chuunins-=src
			src.loc=MapLoadSpawn()
		if(village!="Akatsuki")
			for(var/obj/Inventory/Clothing/Shirt/Akatsuki_Robe/O in src)
				if(ClothingOverlays[O.section]==O.icon)RemoveSection(O.section)
				del(O)
		if(rank!="ANBU")
			for(var/obj/Inventory/Clothing/Masks/Anbu/O in src)
				if(ClothingOverlays[O.section]==O.icon)RemoveSection(O.section)
				del(O)
		if(loc in block(locate(71,95,4),locate(200,163,4))) // If they are in FoD
			loc=MapLoadSpawn() // Remember to change depending on villages!
			for(var/obj/ChuuninExam/Scrolls/S in src)del(S)
		if(loc in block(locate(113,29,4),locate(146,58,2)))loc=MapLoadSpawn()
		if(NaraTarget)
			var/mob/M=NaraTarget
			M.move=1
			M.injutsu=0
			M.canattack=1
			NaraTarget=null
		if(Prisoner)
			var/mob/M=Prisoner
			M.client.eye=M
			M.client:perspective = EYE_PERSPECTIVE
			M.move=1
			M.canattack=1
			M.injutsu=0
			Prisoner=null
	//	if(src.key&&src.name)world<<"[src.name] has logged out!"
		if(Squad)
			if(Squad.Leader == ckey)del Squad
			else if(Squad.Members.Find(ckey))
				for(var/i in Squad.Members)
					var/mob/player/P = getOwner(i)
					P.Squad.Members -= ckey
				var/mob/player/P = getOwner(Squad.Leader)
				P.Squad.Members -= ckey
		for(var/mob/Clones/C in world)if(C.Owner==src)del(C)
		var/Faction/c=getFaction(src.Faction)
		if(c)
			c.onlinemembers -= usr
			c.members[rname] = list(key, level, Factionrank)
			usr.verbs -= Factionverbs
	//	for(var/obj/O in world) // RAGEEEE This kept me busy for a good hour and a half trying to figure out why Jutsus were being randomly
	//		if(O.owner == src) // Deleted! Whoever did this needs to be shot, lol.
	//			del(O)
		if(!src.key)
			world.log << "[src.rname] has had an error while logging out. Mob deleted."
			del src
			return
		if(src.ownkey && src.ownkey != src.key) //This means that something went wrong.
			world.log << "[src.rname] has had an error while logging out. Mob deleted."
			del src
			return
		src.overlays-=src.overlays
		//image('Jutsus.dmi',"burning")
		//src.overlays-=image('Jutsus2.dmi',"Meat Tank")
		pixel_y = 0
		pixel_x = 0
		//var/list/possible_entries = typesof(/mob/Jutsus/verb)
		//var/list/current_verbs = src.verbs.Copy()
		//for(var/R in current_verbs) if(!(R in possible_entries)) current_verbs -= R
		if(!src.key) //This means that they're simply switching mobs
			world.log << "[src.rname] has left their mob without logging out."
			del src
			return
		var/letter = copytext(Logins,1,2)
		if(fexists("Players/[letter]/[Logins].sav")) fdel("Players/[letter]/[Logins].sav")
		var/savefile/F = new("Players/[letter]/[Logins].sav")
	//	var/list/Jutsus=list()
	//	for(var/obj/Jutsus/O in JutsusLearnt)
	//		if(istype(O))
	//			Jutsus.Add(O)
	//			world.log<<"Added [O] to Jutsus."
	//			world.log<<"Jutsus.len is now [Jutsus.len]"
		ASSERT(src && ismob(src))
		F["x"] << src.x
		F["y"] << src.y
		F["z"] << src.z
		F["Clan"] << src.Clan
		F["Password"] << Password
		//F["Jutsus"] << Jutsus
		//F["verbs"] << current_verbs
		F["mob"] << src
		SendSavefile(F,Logins)
		del(src)
		..()
mob/proc/ASave()
	while(src)
		Save()
		sleep(600*3)//Three minutes to save periodically!
mob/proc/Save()
	var/letter = copytext(Logins,1,2)
	if(fexists("Players/[letter]/[Logins].sav")) fdel("Players/[letter]/[Logins].sav")
	var/savefile/F = new("Players/[letter]/[Logins].sav")
	ASSERT(src && ismob(src))
	F["x"] << src.x
	F["y"] << src.y
	F["z"] << src.z
	F["Clan"] << src.Clan
	F["Password"] << Password
	//F["Jutsus"] << Jutsus
	//F["verbs"] << current_verbs
	F["mob"] << src
	SendSavefile(F,Logins)
	src<<output("Game saved successfully.","actionoutput")
mob
	var/tmp
		Channel="Say"
	verb
		WorldAddy()
			set hidden=1
			usr << output("<FONT FACE= Times New Roman>byond://[world.internet_address]:[world.port]", "actionoutput")
	verb
		CloseBrowser()
			set hidden=1
			winset(src, null, {"
						mainwindow.BrowserChild.is-visible = "false";
					"})
		MiniWindow()
			set hidden=1
			winset(usr, "mainwindow", "is-minimized=true")
		ChangeChannel()
			set hidden=1
			if(Channel=="Say")
				Channel="Whisper"
				src<<"Now speaking in: [Channel]. Type a name in dashes, and then your message.."
				src<<"Example: -Username- Message"
				return
		//	if(Channel=="Whisper") // World
		//		Channel="Village"
		//		src<<"Now speaking in: [Channel]"
		//		return
			if(Squad && Channel=="Village") // Squad  Squad AND Channel is Village
				Channel="Squad"
				src<<"Now speaking in: [Channel]"
				return
			if(Channel=="Village" || Channel=="Squad") // Say -- Village or Squad
				Channel="Say"
				src<<"Now speaking in: [Channel]"
				return
			if(Faction && getFaction(src.Faction))
				if(Channel=="Whisper") // Village
					Channel="Faction"
					src<<"Now speaking in: [Channel]"
					return
			if(village)
				if(Channel=="Whisper" || Channel=="Faction") // Village Village AND Channel is World
					Channel="Village"
					src<<"Now speaking in: [Channel]"
					return
mob/player
	var/SayUp
	see_in_dark=3
	New()
		..()
		if(!src.client)src.beAI()
	verb
		Winsay()
			set hidden=1
			if(Muted)
				src<<"You're muted!"
				return
			if(SayUp)
				SayUp=0
				winset(usr, null, {"
				SayBoxChild.focus      = "false";
				SayBoxChild.is-visible      = "false";
				"})
				winset(src, null, {"
				MainWindow.Maplink.focus      = "true";
				"})
				return
			winset(usr, null, {"
				SayBoxChild.focus      = "true";
				SayBoxChild.is-visible      = "true";
			"})
			SayUp=1
	verb
		ChatBox()
			set hidden=1
			if(src.chatbox)
				src.chatbox=0
				winset(usr, null, {"
					ChatOut.focus      = "false";
					ChatOut.is-visible      = "false";
				"})
			else
				if(!src.chatbox)
					src.chatbox=1
					winset(usr, null, {"
						ChatOut.focus      = "true";
						ChatOut.is-visible      = "true";
					"})
mob
	var
		tmp
			statbox=0
			jutsutab=0
	verb
		ViewJutsuTab()
			set hidden=1
			if(jutsutab)
				jutsutab=0
				winset(usr, null, {"
				JutsuTabChild.focus      = "false";
				JutsuTabChild.is-visible      = "false";
				"})
				return
			RefreshJutsus()
			winset(usr, null, {"
				JutsuTabChild.focus      = "true";
				JutsuTabChild.is-visible      = "true";
			"})
			jutsutab=1
		RefreshJutsus()
			set hidden=1
			winset(src,"JutsuTab.Grid","cells=0x0")
			var/Row = 1
			src<<output("","Grid:1,1")
			for(var/obj/Jutsus/O in src.JutsusLearnt)
				Row++
				src << output(O,"Grid:1,[Row]")
		Stats()
			set hidden=1
			if(usr.statbox==1)
				usr.statbox=0
				winset(usr, null, {"
					Stats.focus      = "false";
					Stats.is-visible      = "false";
				"})
			else
				if(usr.statbox==0)
					usr.statbox=1
					winset(usr, null, {"
						Stats.focus      = "true";
						Stats.is-visible      = "true";
						Status.Name.text      = "[usr.name]";
						Status.Level.text      = "[usr.level]";
						Status.EXP.text      = "[usr.exp]/[usr.maxexp]";
						Status.Tai.text      = "[usr.Strenght]([usr.Strenghtexp]/[usr.maxStrenghtexp])";
						Status.Nin.text      = "[usr.ninjutsu]([usr.ninexp]/[usr.maxninexp])";
						Status.Gen.text      = "[usr.genjutsu]([usr.genexp]/[usr.maxgenexp])";
						Status.Str.text      = "[usr.Strenght]([usr.Strenghtexp]/[usr.maxStrenghtexp])";
						Status.Def.text      = "[usr.defence]([usr.defexp]/[usr.maxdefexp])";
						Status.Str2.text      = "[usr.Strenght]([usr.Strenghtexp]/[usr.maxStrenghtexp])";
						Status.Def2.text      = "[usr.defence]([usr.defexp]/[usr.maxdefexp])";
						Status.Agi.text      = "[usr.agility]([usr.agilityexp]/[usr.maxagilityexp])";
						Status.Health.text      = "([usr.health]/[usr.maxhealth])";
						Status.Chakra.text      = "([usr.chakra]/[usr.maxchakra])";
						Status.statpoints.text      = "[usr.statpoints] -- [usr.skillpoints]";
					"})
		RefreshStats()
			set hidden=1
			winset(usr, null, {"
						Stats.focus      = "true";
						Stats.is-visible      = "true";
						Status.Name.text      = "[usr.name]";
						Status.Level.text      = "[usr.level]";
						Status.EXP.text      = "[usr.exp]/[usr.maxexp]";
						Status.Tai.text      = "[usr.Strenght]([usr.Strenghtexp]/[usr.maxStrenghtexp])";
						Status.Nin.text      = "[usr.ninjutsu]([usr.ninexp]/[usr.maxninexp])";
						Status.Gen.text      = "[usr.genjutsu]([usr.genexp]/[usr.maxgenexp])";
						Status.Str.text      = "[usr.Strenght]([usr.Strenghtexp]/[usr.maxStrenghtexp])";
						Status.Def.text      = "[usr.defence]([usr.defexp]/[usr.maxdefexp])";
						Status.Str2.text      = "[usr.Strenght]([usr.Strenghtexp]/[usr.maxStrenghtexp])";
						Status.Def2.text      = "[usr.defence]([usr.defexp]/[usr.maxdefexp])";
						Status.Agi.text      = "[usr.agility]([usr.agilityexp]/[usr.maxagilityexp])";
						Status.Health.text      = "([usr.health]/[usr.maxhealth])";
						Status.Chakra.text      = "([usr.chakra]/[usr.maxchakra])";
						Status.statpoints.text      = "[usr.statpoints] -- [usr.skillpoints]";
					"})
		StrenghtUp()
			set hidden=1
			if(statpoints<1)
				src<<output("<font color_=red>Insufficent statpoints.</Font>","actionoutput")
				return
			statpoints--
			Strenght++
			src<<output("<font color_=yellow>You leveled up Strenght!</Font>","actionoutput")
			RefreshStats()
		DefenceUp()
			set hidden=1
			if(statpoints<1)
				src<<output("<font color_=red>Insufficent statpoints.</Font>","actionoutput")
				return
			statpoints--
			defence++
			src<<output("<font color_=yellow>You leveled up Defence!</Font>","actionoutput")
			RefreshStats()
		AgilityUp()
			set hidden=1
			if(statpoints<1)
				src<<output("<font color_=red>Insufficent statpoints.</Font>","actionoutput")
				return
			statpoints--
			agility++
			src<<output("<font color_=yellow>You leveled up Agility!</Font>","actionoutput")
			RefreshStats()
		HealthUp()
			set hidden=1
			if(statpoints<1)
				src<<output("<font color_=red>Insufficent statpoints.</Font>","actionoutput")
				return
			statpoints--
			maxhealth+=25
			src<<output("<font color_=yellow>You leveled up Health!</Font>","actionoutput")
			RefreshStats()
		ChakraUp()
			set hidden=1
			if(statpoints<1)
				src<<output("<font color_=red>Insufficent statpoints.</Font>","actionoutput")
				return
			statpoints--
			maxchakra+=20
			src<<output("<font color_=yellow>You leveled up Chakra!</Font>","actionoutput")
			RefreshStats()
mob
	var
		InventoryUp = 0//Variable telling whether your OSI is up, or not
		//AdminUp=0
		KageUp=0
		OptionsUp=0
	verb
		LeaveVillage()
			set hidden=1
			if(village=="Missing-Nin") return
			if(rank=="Missing-Nin") return
			if(skalert("Are you sure you want to leave your village?","Confirmation",list("Yes","No"))=="Yes")
				world<<output("[src.name] has defected from the [src.village] village.","actionoutput")
				if(village=="Akatsuki")
					for(var/obj/Inventory/Clothing/Shirt/Akatsuki_Robe/O in src)
						if(ClothingOverlays[O.section]==O.icon)RemoveSection(O.section)
						del(O)
					src.overlays=null
					src.ReAddClothing()
					src.RestoreOverlays()
					src.RemoveAdminVerbs()
				village="Missing-Nin"
				rank="Missing-Nin"
		OptionsPanel()
			set hidden=1
			if(usr.dead==0)
				if(usr.OptionsUp == 0)
					usr.OptionsUp = 1
					//src.UpdateInventory()
					if(getFaction(src.Faction))
						winset(src, null, {"
						Options.FactionTab.is-visible = "true";
					"})
					if(Squad) if(Squad.Leader == ckey) if(Squad.Members.len>=4)
						winset(src, null, {"
						Options.FactionTab.is-visible = "true";
					"})
					winset(src, null, {"
						mainwindow.OptionsChild.is-visible = "true";
					"})
				else
					usr.OptionsUp = 0
					//src.UpdateInventory()
					winset(src, null, {"
						mainwindow.OptionsChild.is-visible = "false";
					"})
					winset(src, null, {"
						Options.FactionTab.is-visible = "false";
					"})
		KagePanel()
			set hidden=1
			if(usr.dead==0)
				if(usr.KageUp == 0)
					usr.KageUp = 1
					//src.UpdateInventory()
					winset(src, null, {"
						mainwindow.KageChild.is-visible = "true";
					"})
				else
					usr.KageUp = 0
					//src.UpdateInventory()
					winset(src, null, {"
						mainwindow.KageChild.is-visible = "false";
					"})
	//	AdminUp()
	//		set hidden=1
	//		if(usr.dead==0)
	//			if(usr.AdminUp == 0)
	//				usr.AdminUp = 1
	//				//src.UpdateInventory()
	//				winset(src, null, {"
	//					mainwindow.AdminChild.is-visible = "true";
	//				"})
	///			else
	//				usr.AdminUp = 0
	//				//src.UpdateInventory()
	//				winset(src, null, {"
	//					mainwindow.AdminChild.is-visible = "false";
	//				"})
		RefreshInventory()
			set hidden=1
			if(!client) return
			winset(src,"Equip.Ryo","text=\"Ryo: [Ryo]\"")
			winset(src,"Equip.Items","text=\"Items: [items]/[maxitems]\"")
			winset(src,"Equip.GridEquip","cells=0x0")
			var/Row = 1
		//	src<<output("Ryo:","Equip.GridEquip:1,1")
		//	src<<output("Items:","Equip.GridEquip:1,2")
		//	src<<output("[src.items]/[src.maxitems]","Equip.GridEquip:2,2")
			src<<output(" ","Equip.GridEquip:1,1")
			for(var/obj/O in src.contents)
				Row++
				src << output(O,"Equip.GridEquip:1,[Row]")
				src << output("[O.suffix]","Equip.GridEquip:2,[Row]")
			sleep(40)
		Inventory()
			set hidden=1
			if(usr.dead==0)
				if(usr.InventoryUp == 0)
					usr.InventoryUp = 1
					//src.UpdateInventory()
					winset(src, null, {"
						mainwindow.InvenChild.is-visible = "true";
					"})
					winset(usr, "ItemName", "text=\"\"")
					winset(usr, "ItemPic", "image=\"\"")
					usr<<output("<center><font size = 2><font color_=white><Body BGcolor_ = #2E2E2E>","ItemInfo")
					RefreshInventory()
				else
					if(usr.InventoryUp)
						winset(usr, "ItemName", "text=\"\"")
						winset(usr, "ItemPic", "image=\"\"")
						usr<<output("<center><font size = 2><font color_=white><Body BGcolor_ = #2E2E2E>","ItemInfo")
						winset(src, null, {"
							mainwindow.InvenChild.is-visible = "false";
						"})
						usr.InventoryUp = 0
mob/var/tmp/checkcuss
proc
	symbol(length as num)
		var/T
		for(var/i = 0,i < length,i++)
			T += "*"
			//T += pick("!","@","#","$","%","^","&","*")
		return T
mob
	proc
		filter_(msg as text)
			var/txt = lowertext(msg)
			var/a
			var/out
			for(var/cuss in Badwords)
				if(findtext(txt,"[cuss]"))
					for(var/i = 1, i <= length(txt))
						a = copytext(msg, i , i+length(cuss))
						if(lowertext(a) == "[cuss]")
							a = symbol(length(cuss))
							i+= length(cuss)
							out += "[a]"
							usr.checkcuss = 1
						else
							out += copytext(msg, i, i+1)
							i ++
					msg = out
					txt = lowertext(msg)
					out = ""
			return msg
proc
	filter_(msg as text)
		var/txt = lowertext(msg)
		var/a
		var/out
		for(var/cuss in Badwords)
			if(findtext(txt,"[cuss]"))
				for(var/i = 1, i <= length(txt))
					a = copytext(msg, i , i+length(cuss))
					if(lowertext(a) == "[cuss]")
						a = symbol(length(cuss))
						i+= length(cuss)
						out += "[a]"
					else
						out += copytext(msg, i, i+1)
						i ++
				msg = out
				txt = lowertext(msg)
				out = ""
		return msg
mob/player
	verb
		say(msg as text)
			set hidden=1
			//switch(village)
			//	if("Hidden Sand")
			//		namecolor_="#f4a460"
			//	if("Hidden Leaf")
			//		namecolor_="green"
			//	if("Missing-Nin")
			//		namecolor_="white"
			//	if("Akatsuki")
			//		namecolor_="#dc143c"
			var/lengtext = length(msg)
			SayUp=0
			winset(src, null, {"
				SayBoxChild.focus      = "false";
				SayBoxChild.is-visible      = "false";
			"})
			winset(src, null, {"
				MainWindow.Maplink.focus      = "true";
			"})
			if(Muted) return
			if(lengtext>300) return
			if(lengtext > 10 && !usr.admin)
				var/caps = 0
				for(var/i=1 to lengtext)
					var/l = text2ascii(msg,i)
					if(l > 64 && l < 93) caps ++
					if(l==32||l==255) lengtext --
				var/percent = 20
				switch(lengtext)
					if(0 to 3)percent = 100
					if(4 to 7)percent = 80
					if(8 to 11)percent = 60
					if(12 to 15)percent = 30
				if((100 * (caps / lengtext)) > percent)msg = lowertext(msg)
			if(findtext(msg,lowertext("/World"))==1)
				usr.WorldAddy()
				return
		//	if(findtext(msg,"/Namecolor_")==1)
		//		usr.ChangeNamecolor_()
		//		return
		//	if(findtext(msg,"/Chatcolor_")==1)
		//		usr.ChangeTextcolor_()
		//		return
			if(findtext(msg,lowertext("/Mute"))==1)
				usr.Vote_Mute()
				return
			if(findtext(msg,lowertext("/Help"))==1)
				usr.Help()
				return
			if(findtext(msg,lowertext("/Stuck"))==1)
				usr.Stuck()
				return
			if(!usr.likeaclone)
				if(msg)
					if(Channel=="Say")
						if(usr.admin) view(usr)<<"<b><font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>"
						else view(usr)<<filter_("<font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>")
					if(Channel=="World")
						if(usr.admin) world<<"<b><font color_=red>World-</font><font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>"
						else world<<filter_("<font color_=red>World-</font><font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>")
					if(Channel=="Squad")
						if(!Squad) return
						for(var/i in Squad.Members)
							var/mob/M=getOwner(i)
							if(!M) continue
							if(usr.admin) M<<"<b><font color_=white>Radio-</font><font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>"
							else M<<filter_("<font color_=white>Radio-</font><font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>")
						var/mob/player/Leader=getOwner(Squad.Leader)
						if(usr.admin) Leader<<"<b><font color_=white>Radio-</font><font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>"
						else Leader<<filter_("<font color_=white>Radio-</font><font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>")
					if(Channel=="Village")
						for(var/mob/player/M in world) if(M.village==src.village||M.admin)
							if(usr.admin) M<<"<b><font color_=yellow>[src.village]-[src.rank]-</font><font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>"
							else M<<filter_("<font color_=yellow>[src.village]-[src.rank]-</font><font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>")
					if(Channel=="Faction")
						var/Faction/faction=getFaction(src.Faction)
						if(!faction) return
						for(var/mob/player/p in world)
							var/t
							if(getFaction(p.Faction) == getFaction(src.Faction)) t=1
							if(p.admin || t)
								p << filter_("<font color_ = [faction.color_]><b>[faction.name]-</b></font><font color_=[usr.namecolor_]>([usr.name]):</Font><font color_=[usr.chatcolor_]> [html_encode(msg)]</font>")
					if(Channel=="Whisper")
						var/Quotation=findtext(msg,"-",2)
						if(!Quotation) return
						var/Person=copytext(msg,2,Quotation)
						var/Message=copytext(msg,Quotation)
						var/mob/t
						for(var/mob/player/M in world)if(Person==M.name)t=M
						if(t)
							src<<"<b><u>You whisper:</u></b> [Message]"
							t<<"<b><u>[src] whispers:</u></b> [Message]"
						else
							src<<"Unable to find: [Person]"
							return
			else
				if(msg&&Channel=="Say")
					var/mob/SC = usr.likeaclone
					if(usr.admin) view(SC)<<"<b><font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>"
					else view(SC)<<filter_("<font color_=[usr.namecolor_]>([usr.name]): </Font><font color_=[usr.chatcolor_]>[html_encode(msg)]</Font>")
mob
	proc
		Help()
			src<<"/Stuck -- Will teleport you out of the area after 20 seconds."
			src<<"/World -- Shows the current servers IP address."
			src<<"/Mute -- Vote to mute a player."
			src<<"/Boot -- Vote to boot a player."
			src<<"/Help -- View all commands."
	//	ChangeNamecolor_()
	//		namecolor_ = input("What color_ will your name be?") as null|color_
	//	ChangeTextcolor_()
	//		chatcolor_=input("What color_ will your chat text be?") as null|color_
		Stuck()
			if(Tutorial!=6)
				src<<"You're in the tutorial. Please finish it before using this."
				return
			src<<"You are about to be teleported out of the area. Please do not move or touch any buttons for 20 seconds"
			sleep(200)
			if(src.client.inactivity >= 200)
				src.loc = MapLoadSpawn()
				src.move=1
				src.injutsu=0
				src.canattack=1
				src.firing=0
			else src<<"Results show that you have moved or touched a button within the last 20 seconds."
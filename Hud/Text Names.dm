obj
	letters
		icon='Letters.dmi'
		layer=MOB_LAYER
atom
	var/tmp/list/Name=list()
	var/color_=rgb(0,0,0)
	var/list/FactionName=list()
	proc
		Name(text as text)
			var/color_s
			if(ismob(src))
				var/mob/M=src
				switch(M.village)
					if("Hidden Sand")color_s="#f4a460"
					if("Hidden Leaf")color_s="green"
					if("Missing-Nin")color_s="white"
					if("Akatsuki")color_s="#dc143c"
					//if("Hidden Sound")color_s="#9370db"
					if("Hidden Sound")color_s="#800080"
				if(M.admin)color_s="#FFFF00"
			if(length(text)>=21)
				text=copytext(text,1,21)
				text+="..."
			var/list/letters=list()
			var/CX
			var/OOE=(length(text))
			if(OOE%2==0)CX+=11-((length(text))/2*1)
			else CX+=12-((length(text))/2*1)
			for(var/a=1, a<length(text)+1, a++)
				letters+=copytext(text,a,a+1)
			for(var/X in letters)
				if(Name.len)
					if(Name["[X]-[CX]-[color_s]"])
						src.overlays+=Name["[X]-[CX]-[color_s]"]
						CX+=6
						continue
				var/obj/letters/O=new/obj/letters
				O.icon_state=X
				O.pixel_x=CX
				O.pixel_y=-25
				O.icon=O.icon-src.color_
				if(color_s)
					var/icon/I = new(O.icon)
					I.Blend(color_s, ICON_MULTIPLY)
					O.icon=I
				src.Name["[X]-[CX]-[color_s]"]=O
				CX+=6
				src.overlays+=O
			if(!ismob(src)) return
			var/Faction/faction=getFaction(src:Faction)
			if(faction&&faction.color_)Faction("[faction.name]",faction.color_)
		Faction(text as text, color_s)
			text=filter_(html_encode(text))
			if(length(text)>=21)
				text=copytext(text,1,21)
				text+="..."
			var/list/letters=list()
			var/CX
			var/OOE=(length(text))
			if(OOE%2==0)CX+=11-((length(text))/2*1)
			else CX+=12-((length(text))/2*1)
			for(var/a=1, a<length(text)+1, a++)
				letters+=copytext(text,a,a+1)
			for(var/X in letters)
				if(FactionName.len)
					if(FactionName["[X]-[CX]-[color_s]"])
						src.overlays+=FactionName["[X]-[CX]-[color_s]"]
						CX+=6
						continue
				var/obj/letters/O=new/obj/letters
				O.icon_state=X
				O.pixel_x=CX
				O.pixel_y=-37
				O.icon=O.icon-src.color_
				if(color_s)
					var/icon/I = new(O.icon)
					I.Blend(color_s, ICON_MULTIPLY)
					O.icon=I
				src.FactionName["[X]-[CX]-[color_s]"]=O
				CX+=6
				src.overlays+=O

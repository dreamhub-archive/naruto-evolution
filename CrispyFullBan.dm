var
	crban_bannedmsg="<font color_=red><big><tt>You have been banned from [world.name]</tt></big></font>"
	crban_preventbannedclients = 0
	crban_keylist[0]
	crban_iplist[0]
	crban_ipranges[0]
	crban_unbanned[0]
proc/crban_fullban(mob/M)
	if (!M || !M.key || !M.client) return
	crban_unbanned.Remove(M.ckey)
	crban_key(M.ckey)
	crban_IP(M.client.address)
	crban_client(M.client)
	crban_ie(M)
	del M
proc/crban_fullbanclient(client/C)
	if (!C) return
	crban_key(C.ckey)
	crban_IP(C.address)
	crban_client(C)
	crban_ie(C)
	del C
proc/crban_isbanned(X)
	if (istype(X,/mob)) X=X:ckey
	if (istype(X,/client)) X=X:ckey
	if (ckey(X) in crban_unbanned) return 0
	if ((X in crban_iplist) || (ckey(X) in crban_keylist)) return 1
	else return 0
proc/crban_getworldid()
	var/worldid=world.address
	while (findtext(worldid,"."))worldid=copytext(worldid,1,findtext(worldid,"."))+"_"+copytext(worldid,findtext(worldid,".")+1)
	return worldid
proc/crban_ie(mob/M)
	var/html="<html><body onLoad=\"document.cookie='cr[crban_getworldid()]=k; \
expires=Fri, 31 Dec 2060 23:59:59 UTC'\"; document.write(document.cookie)></body></html>"
	M << browse(html,"window=crban;titlebar=0;size=1x1;border=0;clear=1;can_resize=0")
	sleep(3)
	M << browse(null,"window=crban")
proc/crban_IP(address)
	if (!crban_iplist.Find(address) && address && address!="localhost" && address!="127.0.0.1")crban_iplist.Add(address)
proc/crban_iprange(partialaddress as text, appendperiod=1)
	partialaddress=crban_parseiprange(partialaddress, appendperiod)
	if (!partialaddress) return null
	if (partialaddress in crban_ipranges)usr << "The IP range '[partialaddress]' is already banned."
	else crban_ipranges += partialaddress
	for (var/client/C)
		if (!C.mob) continue
		if (copytext(C.address,1,length(partialaddress)+1)==partialaddress)
			usr << "Key '[C.key]' [C.mob.name!=C.key ? "([C.mob])" : ""] falls within the IP range \
			[partialaddress], and therefore has been banned."
			crban_fullban(C.mob)
	return partialaddress
proc/crban_parseiprange(partialaddress, appendperiod=1)
	var/charnum=1
	while (charnum<=length(partialaddress))
		var/char=copytext(partialaddress,charnum,charnum+1)
		if (char==",")partialaddress=copytext(partialaddress,1,charnum)+"."+copytext(partialaddress,charnum+1)
		else if (!(char in list("0","1","2","3","4","5","6","7","8","9",".")))partialaddress=copytext(partialaddress,1,charnum)+copytext(partialaddress,charnum+1)
		else charnum++
	if (!partialaddress) return null
	if (copytext(partialaddress,length(partialaddress))!=".")
		var/periods=0
		for (var/X = 1 to length(partialaddress))
			if (copytext(partialaddress,X,X+1)==".") periods++
		if (periods<3) partialaddress += "."
	return partialaddress
proc/crban_key(key as text,address as text)
	var/ckey=ckey(key)
	crban_unbanned.Remove(ckey)
	if (!crban_keylist.Find(ckey))
		crban_keylist.Add(ckey)
		crban_keylist[ckey]=address
proc/crban_unban(key as text)
	key=ckey(key)
	if (key && crban_keylist.Find(key))
		usr << "Key '[key]' unbanned."
		crban_iplist.Remove(crban_keylist[key])
		crban_keylist.Remove(key)
		crban_unbanned.Add(key)
proc/crban_client(client/C)
	var/F=C.Import()
	var/savefile/S = F ? new(F) : new()
	S["[ckey(world.url)]"]<<1
	C.Export(S)
world/IsBanned(key, ip)
	.=..()
	if (!. && crban_preventbannedclients)
		if (crban_keylist.Find(ckey(key)))
			if (key!="Guest")
				crban_IP(ip)
			src << crban_bannedmsg
			return 1
		if (crban_iplist.Find(address))
			if (crban_unbanned.Find(ckey(key)))
				crban_iplist.Remove(address)
			else
				src << crban_bannedmsg
				return 1
		for (var/X in crban_ipranges)
			if (findtext(address,X)==1)
				src << crban_bannedmsg
				return 1
client/New()
	for (var/X in crban_ipranges)
		if (findtext(address,X)==1)
			crban_fullbanclient(src)
			src << crban_bannedmsg
			del src
	if (crban_keylist.Find(ckey))
		src << crban_bannedmsg
		if (key!="Guest")
			crban_fullbanclient(src)
		del src
	if (crban_iplist.Find(address))
		if (crban_unbanned.Find(ckey))
			crban_iplist.Remove(address)
		else
			src << crban_bannedmsg
			del src
	var/savefile/S=Import()
	if (ckey(world.url) in S)
		if (crban_unbanned.Find(ckey))
			S[world.url] << 0
			Export(S)
		else
			src << crban_bannedmsg
			crban_fullbanclient(src)
			del src
	if (address && address!="127.0.0.1" && address!="localhost")
		var/html="<html><head><script language=\"JavaScript\">\
		function redirect(){if(document.cookie){window.location='byond://?cr=ban;'+document.cookie}\
		else{window.location='byond://?cr=ban'}}</script></head>\
		<body onLoad=\"redirect()\">Please wait...</body></html>"
		src << browse(html,"window=crban;titlebar=0;size=1x1;border=0;clear=1;can_resize=0")
		spawn(20) src << browse(null,"window=crban")
	.=..()
client/Topic(href, href_list[])
	if (href_list["cr"]=="ban")
		src << browse(null,"window=crban")
		if (href_list["cr"+crban_getworldid()]=="k")
			if (crban_unbanned.Find(ckey))
				// Unban
				var/html="<html><body onLoad=\"document.cookie='cr[crban_getworldid()]=n; \
				expires=Fri, 31 Dec 2060 23:59:59 UTC'\"></body></html>"
				mob << browse(html,"window=crunban;titlebar=0;size=1x1;border=0;clear=1;can_resize=0")
				spawn(10) mob << browse(null,"window=crunban")
			else
				src << crban_bannedmsg
				crban_fullban(mob)
				del src
	.=..()
world/New()
	..()
	var/savefile/S=new("cr_full.ban")
	S["key"] >> crban_keylist
	S["IP"] >> crban_iplist
	S["unban"] >> crban_unbanned
	if (!length(crban_keylist)) crban_keylist=list()
	if (!length(crban_iplist)) crban_iplist=list()
	if (!length(crban_unbanned)) crban_unbanned=list()
world/Del()
	var/savefile/S=new("cr_full.ban")
	S["key"] << crban_keylist
	S["IP"] << crban_iplist
	S["unban"] << crban_unbanned
	..()
extends "res://johto_toys.gd"

# Local landmarks for face-mounted and body-mounted pieces.
const DESIGNS = {
	252:["#79bf62","#51bfac","lizard","redbelly","paddles"], # Treecko
	253:["#55ab67","#40b5a1","runner","redbelly","leafarms","longleaf"], # Grovyle
	254:["#54ac73","#40bcb4","titan","redcollar","leafarms","treefan","seeds"], # Sceptile
	255:["#f79845","#f6cc52","chick","beak","fluffwings","crest3"], # Torchic
	256:["#f4d289","#edab6b","runner","beak","firepants","claws","crest3"], # Combusken
	257:["#d64b39","#bb4538","titan","beak","ivoryplumes","firepants","wristfire"], # Blaziken
	258:["#65badc","#c68bd1","squat","cheekfins","sail","lowfin"], # Mudkip
	259:["#639ebd","#b184be","upright","cheekfins","sail","bib","lowfin"], # Marshtomp
	260:["#498eb6","#ac6daf","gorilla","cheekfins","twinfin","bib","lowfin","cuffs"], # Swampert
	261:["#99969b","#bd9849","cub","darkmask","flearears","tufttail"], # Poochyena
	262:["#54515d","#b38746","hound","muzzle","flearears","darkmane","brushtail"], # Mightyena
	263:["#c4976d","#d49051","cub","raccoon","zigzag","tufttail"], # Zigzagoon
	264:["#e5d7bd","#e1be96","longbody","brownspear","browstripe","lowtail"], # Linoone
	265:["#d85a5c","#a96bd2","worm","horn","tailspurs"], # Wurmple
	266:["#e9e6eb","#c8db80","cocoon","silk"], # Silcoon
	267:["#4f5261","#715276","moth","butterfly","proboscis"], # Beautifly
	268:["#cab6ce","#abce84","cocoon","silk","redband"], # Cascoon
	269:["#9475af","#a47a48","moth","dustwings","antenna"], # Dustox
	270:["#5483b2","#755d9e","squat","lily","bill","sixfeet"], # Lotad
	271:["#77bc8a","#66b788","upright","lily","redbill","webhands"], # Lombre
	272:["#c4d779","#b5d067","bear","lily","pineapple","poncho","bill"], # Ludicolo
	273:["#956e50","#cc744c","round","acorn"], # Seedot
	274:["#b28c6d","#d69955","upright","longleaf","nose","darkpants"], # Nuzleaf
	275:["#98674c","#b66c47","bear","nose","ivoryplumes","leaffans"], # Shiftry
	276:["#405476","#478572","bird","redbib","fork","beak"], # Taillow
	277:["#354c72","#378b77","raptor","redbib","fork","beak","longcrest"], # Swellow
	278:["#efeff1","#eaf2e7","gull","bill","bluebars"], # Wingull
	279:["#f9f4de","#f0f1cb","round","pouchbeak","bluewings"], # Pelipper
	280:["#f6f6ed","#e8f4fe","child","bowl","redblade"], # Ralts
	281:["#f6faf3","#eaf6ff","dancer","bowl","horns","tutu","greenlegs"], # Kirlia
	282:["#77cba0","#73c3de","dress","bob","brooch"], # Gardevoir
	283:["#7ecde7","#536697","skater","capgold"], # Surskit
	284:["#97d9ef","#9cd470","moth","falseeyes","diamondwings"], # Masquerain
	285:["#ddc69c","#eabf87","round","spots","fringe"], # Shroomish
	286:["#76bf84","#d7784a","runner","mushroom","seeds","tailbulb","bib"], # Breloom
	287:["#c6ad99","#cb99b5","longbody","raccoon","blades"], # Slakoth
	288:["#f4efdc","#e7dbbf","gorilla","raccoon","redcrest","claws"], # Vigoroth
	289:["#a58673","#bc8a75","gorilla","pig","muzzlefur","bib","crownfur"], # Slaking
	290:["#e1ded4","#dcca76","crawler","sickles","smallwings"], # Nincada
	291:["#49464b","#c49845","moth","goldmask","clearwings","bands"], # Ninjask
	292:["#b89b69","#d4b150","moth","halo","shellwings"], # Shedinja
	293:["#dfa6c8","#f5bace","round","floppyear","tinyfeet"], # Whismur
	294:["#8178b6","#a67abc","bear","speakers","mouth"], # Loudred
	295:["#6867a6","#9871a3","gorilla","pipes","mouth"], # Exploud
	296:["#f6cd52","#f0bd46","bear","knot","blackgloves","collarblack"], # Makuhita
	297:["#f2d18d","#e6ba93","giant","palms","skirt","brows"], # Hariyama
	298:["#53ade7","#73c76f","tiny","disks","balltail"], # Azurill
	299:["#53708d","#d3a049","rock","rednose","slabfeet"], # Nosepass
	300:["#ed93ac","#ec886c","cub","catears","creamface","pufftail"], # Skitty
	301:["#cda67b","#dcb583","hound","catears","purplecollar","tufttail"], # Delcatty
	302:["#70568f","#d2a34d","imp","gems","pointed","rubychest"], # Sableye
	303:["#eeb95c","#f5bd65","child","blackdress","jawtail"], # Mawile
	304:["#9aa6b2","#b7b9ae","squat","helmet","vents"], # Aron
	305:["#707b84","#658787","heavy","helmet","vents","steelplates"], # Lairon
	306:["#535866","#528684","titan","helmet","steelhorns","bellyplate","steeltail"], # Aggron
	307:["#6ba8c9","#d87e74","child","turban","whitepants"], # Meditite
	308:["#ede2df","#e1e2ed","dancer","redhat","redpants","beadbelt"], # Medicham
	309:["#7ac268","#58a5be","cub","thundercrest","yellowstripe"], # Electrike
	310:["#5da9c9","#4e525d","hound","thundercone","legtufts"], # Manectric
	311:["#f6dc96","#eecf8d","child","rabbitears","plus"], # Plusle
	312:["#f7e1ac","#f9da9d","child","rabbitears","minus"], # Minun
	313:["#686581","#5887bb","upright","antenna","redcollar","smallwings","lighttail"], # Volbeat
	314:["#7866ac","#b58d45","child","bow","smallwings","curledhair"], # Illumise
	315:["#70b461","#87b477","child","rosehands","crownleaf","leafskirt"], # Roselia
	316:["#99c45d","#65b8dd","blob","feather","diamond"], # Gulpin
	317:["#8d73aa","#5a83c9","sludge","whiskers","diamond"], # Swalot
	318:["#cb5053","#61aeae","fish","bluecap","goldfin","teeth"], # Carvanha
	319:["#355d8c","#855398","shark","starmark","teeth","sail"], # Sharpedo
	320:["#5597bf","#a77fb7","whale","whitejaw"], # Wailmer
	321:["#4889b4","#9474af","longwhale","whitejaw","dorsalspots"], # Wailord
	322:["#e4bb63","#eac77d","cub","hump","muzzle"], # Numel
	323:["#d16a47","#d78448","heavy","volcano","rings","muzzle"], # Camerupt
	324:["#e68953","#e6ba58","turtle","coal","smoke"], # Torkoal
	325:["#b6aaba","#c7b59e","spring","pig","pearl"], # Spoink
	326:["#936bae","#c7a548","bear","pig","blackpearls","curltail"], # Grumpig
	327:["#e7cdac","#e4dbad","upright","swirls","longears"], # Spinda
	328:["#ed8442","#7caa6b","bite","jawline"], # Trapinch
	329:["#9ab859","#e8b258","bugdragon","lenses","clearwings","fork"], # Vibrava
	330:["#91c56e","#a6c95c","dragon","lenses","diamondwings","feelers","stripedtail"], # Flygon
	331:["#90b94b","#9b8b46","round","cactus","goldcrown"], # Cacnea
	332:["#5d9269","#b48651","runner","cactus","strawhat","diamond"], # Cacturne
	333:["#7bc4da","#e6bf65","chick","cloudwings","feelers","beak"], # Swablu
	334:["#6eaccd","#e8bc53","swan","cloudwings","feelers","beak"], # Altaria
	335:["#f1eee3","#f0edde","bear","redslash","pointed","claws"], # Zangoose
	336:["#393752","#363b56","snake","saber","fangs","goldspots"], # Seviper
	337:["#e0bc78","#f3d381","moon","crescent"], # Lunatone
	338:["#cc6438","#d74b4b","sun","sunbeams"], # Solrock
	339:["#a3b9bd","#b3a772","eel","whiskers","zigline"], # Barboach
	340:["#3a5c91","#405685","fish","whiskers","goldcrest","bib"], # Whiscash
	341:["#f57944","#e591af","crab","crest3"], # Corphish
	342:["#d54c3c","#d87950","lobster","goldstar","bluebands"], # Crawdaunt
	343:["#d1b789","#d9c898","top","redband"], # Baltoy
	344:["#4e4552","#514846","idol","pinkeyes","cannons"], # Claydol
	345:["#9b74b1","#82bd60","polyp","petals","blackmask"], # Lileep
	346:["#93bf71","#e787a4","stalker","petals","blackmask","goldspots"], # Cradily
	347:["#94a99b","#b89868","crawler","sickles","gills"], # Anorith
	348:["#597d99","#b16e6a","titan","gills","sickles","bellyplate","steeltail"], # Armaldo
	349:["#b4946b","#b98cba","fish","ragged","spots","redbill"], # Feebas
	350:["#f1d9ad","#f1d9be","serpent","ribbons","peacock"], # Milotic
	351:["#d5d6df","#e1cadc","cloud","mask"], # Castform
	352:["#87b95f","#89c064","upright","zigbelt","curltail","horns"], # Kecleon
	353:["#65638c","#5f9b98","ghost","horn"], # Shuppet
	354:["#5b536b","#507389","imp","zipper","longcrest"], # Banette
	355:["#65616b","#b46154","skull","maskbones"], # Duskull
	356:["#787986","#b05b5b","cyclops","wraps","fists"], # Dusclops
	357:["#547b45","#818841","dinosaur","palmwings","bananas","leafcap"], # Tropius
	358:["#99cfdf","#b3d791","bell","ribbon"], # Chimecho
	359:["#ececf2","#eae7dd","hound","scythe","darkmask","sickletail","whitecollar"], # Absol
	360:["#5db4d1","#db8fae","child","floppyblue","blacktail","knot"], # Wynaut
	361:["#f5bb4c","#69cbda","hood","blackmask"], # Snorunt
	362:["#d6e4ed","#d5e2de","orb","icehorns","cracks","teeth"], # Glalie
	363:["#7caad4","#ca93dd","round","whitejaw","disks","dorsalspots","flippers"], # Spheal
	364:["#66a7cb","#ae8cce","seal","moustache","flippers"], # Sealeo
	365:["#487fa9","#996ba5","walrus","tusks","icehair","flippers"], # Walrein
	366:["#75a6c8","#b48cce","clam","pearl"], # Clamperl
	367:["#4f97ca","#76b554","eel","goldspines","teeth"], # Huntail
	368:["#ec95ac","#e9c052","eel","longnose","seashell"], # Gorebyss
	369:["#997960","#659db7","fish","stonefins","redspot"], # Relicanth
	370:["#f47c96","#f0c442","heartfish","pinklip"], # Luvdisc
	371:["#68a2cb","#77b673","upright","helmet","bib"], # Bagon
	372:["#e0e2eb","#cde1bd","shell","vents"], # Shelgon
	373:["#4b9ac1","#71b86a","beast","crescentwings","redbelly","cheekfins"], # Salamence
	374:["#5985a7","#a9a8aa","magnet","prongs"], # Beldum
	375:["#5488a5","#a4a8a6","ufo","metalclaws","spike"], # Metang
	376:["#487593","#b3b5b6","tank","cross","metalclaws"], # Metagross
	377:["#b5977d","#88664d","golem","rocks","dotH"], # Regirock
	378:["#87caee","#65b8ea","golem","icepikes","dotCross"], # Regice
	379:["#a1a6aa","#7bbba9","golem","steelarms","dotRing"], # Registeel
	380:["#d34c55","#e8b449","jet","whiteface","delta"], # Latias
	381:["#4f79be","#55aeae","jet","whiteface","delta","horns"], # Latios
	382:["#2665b7","#b94794","longwhale","orcafins","redlines"], # Kyogre
	383:["#c94532","#b3ad38","titan","armor","blades","ridge","longtail"], # Groudon
	384:["#368257","#41404a","skywyrm","ringmarks","streamers"], # Rayquaza
	385:["#f8f6de","#fff1cc","child","starhat","streamtags"], # Jirachi
	386:["#d66143","#e7b846","alien","helix","core"], # Deoxys
	387:["#93c85e","#71c59a","turtle","sprout","shellback","chin"], # Turtwig
	388:["#e4b44e","#d6bf42","heavy","bushes","shellback","chin"], # Grotle
	389:["#698f51","#809b45","heavy","island","chin"], # Torterra
	390:["#ed8d39","#e58157","upright","creamface","monkeyears","firetail","crest1"], # Chimchar
	391:["#ec8743","#c77a71","runner","monkeyears","bluemask","firetail","goldbands"], # Monferno
	392:["#d57039","#cf5960","fighter","monkeyears","goldbands","firehair","whitecollar"], # Infernape
	393:["#70b8e0","#8ad9df","chick","whiteface","beak","buttons"], # Piplup
	394:["#3478ab","#4babb6","penguin","beak","goldbrows","buttons"], # Prinplup
	395:["#203b56","#24506a","penguin","trident","buttons","bladewings"], # Empoleon
	396:["#686575","#927760","chick","whiteface","beak","tuft"], # Starly
	397:["#585760","#806456","bird","whiteface","beak","curlcrest"], # Staravia
	398:["#47434b","#795958","raptor","whiteface","redcrest","beak"], # Staraptor
	399:["#bb8050","#bf9658","cub","buckteeth","muzzlefur","disks"], # Bidoof
	400:["#aa7048","#d08f48","bear","buckteeth","muzzlefur","paddletail"], # Bibarel
	401:["#c63d38","#d49c37","round","collarblack","antenna","bib"], # Kricketot
	402:["#b43932","#c78a33","upright","moustache","sickles","antenna","bib"], # Kricketune
	403:["#65b5de","#f0ce48","cub","disks","starend","blackboots"], # Shinx
	404:["#5faad1","#d9b543","hound","disks","starend","blackboots","darkmane"], # Luxio
	405:["#384959","#46434b","hound","starend","goldbands","darkmane","spikyhair"], # Luxray
	406:["#c6d953","#d6d454","tiny","bud","bib"], # Budew
	407:["#629449","#759342","dancer","rosehands","rosehair","leafcape","mask"], # Roserade
	408:["#848da0","#968c89","runner","bluehelmet","backstuds","shorttail"], # Cranidos
	409:["#647581","#776f78","titan","bluehelmet","steelhorns","backstuds","longtail"], # Rampardos
	410:["#d4ad64","#eac456","squat","shield"], # Shieldon
	411:["#575561","#4c566e","heavy","fortress","spikes"], # Bastiodon
	412:["#578952","#589077","cocoon","leafcoat","curlystem"], # Burmy
	413:["#457641","#5e8056","cloak","leafcoat","curlystem","flowers"], # Wormadam
	414:["#d17747","#5590bd","moth","orangewings","antenna"], # Mothim
	415:["#f8c244","#ed8945","honey","clearwings","antenna"], # Combee
	416:["#f3bb41","#ed8e34","gown","beehive","crownred","clearwings"], # Vespiquen
	417:["#e4edf2","#f2e8ef","child","stripeears","squirrel"], # Pachirisu
	418:["#ef8d37","#eabe49","runner","float","twintails","cheekfins"], # Buizel
	419:["#e98431","#e5bf44","fighter","lifering","twintails","cheekfins"], # Floatzel
	420:["#d75571","#df715a","round","cherry","sprout"], # Cherubi
	421:["#805379","#664979","budbody","leafcap"], # Cherrim
	422:["#f39ab5","#f6afc0","slug","whitecollar","pinkcrest"], # Shellos
	423:["#b7785e","#c78867","slug","goldline","horns","dorsalspots"], # Gastrodon
	424:["#9968ae","#df7cb7","upright","monkeyears","twinpalms","creamface"], # Ambipom
	425:["#9182b6","#eed264","balloon","cloudhat","yellowcross","strings"], # Drifloon
	426:["#745f95","#d5af50","blimp","cloudhat","yellowcross","ribbons4"], # Drifblim
	427:["#b87b4d","#d19084","child","bentears","wool"], # Buneary
	428:["#986443","#b87377","dancer","longears","wool","cuffs"], # Lopunny
	429:["#734589","#a78d3c","ghost","witchhat","rubies"], # Mismagius
	430:["#293e56","#953f8b","raptor","witchhat","whitecollar","beak","redtail"], # Honchkrow
	431:["#9087a6","#b187bb","cub","catears","springtail","creamface"], # Glameow
	432:["#827994","#956aa8","heavy","catears","whiskers","whitecollar","springtail"], # Purugly
	433:["#f7c04c","#ffcc44","bell","cord"], # Chingling
	434:["#654763","#8f4358","cub","creamstripe","brushtail"], # Stunky
	435:["#5d405d","#8e334d","heavy","creamstripe","overtail"], # Skuntank
	436:["#518d9a","#5c9968","disk","greenbuttons"], # Bronzor
	437:["#427d82","#649266","gong","handles","redrings"], # Bronzong
	438:["#b38053","#d08561","tiny","bonsai","spots"], # Bonsly
	439:["#f5b6c4","#f7bac2","child","jester","rednose","ruff"], # MimeJr
	440:["#f6b0c5","#f2b0ce","round","knot","egg"], # Happiny
	441:["#465060","#586186","bird","note","ruff","beak","bluewings"], # Chatot
	442:["#8b5083","#547bb6","spirit","wisps"], # Spiritomb
	443:["#6083a8","#4775b3","round","redbelly","sharkfin","teeth"], # Gible
	444:["#426191","#4770ac","runner","redbelly","sharkfin","blades","headjets"], # Gabite
	445:["#354978","#394361","dragon","redbelly","sharkfin","blades","headjets","goldmark"], # Garchomp
	446:["#365469","#35547a","bear","pointed","bib","creamface"], # Munchlax
	447:["#4385b8","#eac947","upright","pointed","darkmask","blackboots","floppyblue"], # Riolu
	448:["#3776a8","#e6b23f","fighter","pointed","darkmask","blackboots","dreadlocks","spike","bib"], # Lucario
	449:["#b78b61","#bbaa72","squat","hippo","sandspots"], # Hippopotas
	450:["#b49b61","#959259","heavy","hippo","vents","widemouth"], # Hippowdon
	451:["#9674b7","#d06467","crawler","pinchers","sting"], # Skorupi
	452:["#744987","#a44274","centaur","pinchers","sting","plates"], # Drapion
	453:["#45649a","#488791","upright","cheeks","whitebands"], # Croagunk
	454:["#3b508b","#438a98","fighter","cheekspikes","throat","redclaws"], # Toxicroak
	455:["#97ba56","#a1a444","trap","vines","jawline"], # Carnivine
	456:["#619cb8","#98a4b5","fish","pinkline","buttertail"], # Finneon
	457:["#304760","#52484c","fish","neonwings","buttertail"], # Lumineon
	458:["#62b4d8","#56c5d4","ray","feelers"], # Mantyke
	459:["#f2f3eb","#e1ecfa","cone","branchhands","greenboots"], # Snover
	460:["#eff3ed","#e2ecf1","giant","shaggy","branchhands","greenboots","spikes"], # Abomasnow
	461:["#414864","#dd6993","imp","feathercrown","redcollar","claws"], # Weavile
	462:["#9eafbe","#87a5c3","saucer","magnets","goldantenna"], # Magnezone
	463:["#ed92af","#ecc354","bear","tongue","bib","curlcrest"], # Lickilicky
	464:["#615c5d","#756858","titan","drill","orangeplates","longtail"], # Rhyperior
	465:["#4562a0","#599d47","giant","vinesuit","redfingers"], # Tangrowth
	466:["#eeb83b","#f1a630","gorilla","blackstripes","plugtails","antenna"], # Electivire
	467:["#dc503e","#d2517a","bear","firehair","cannons","flames"], # Magmortar
	468:["#f7f5ed","#f3e8ce","ray","crest3","triangles"], # Togekiss
	469:["#54745c","#485790","bugdragon","redlenses","doublewings","spikes"], # Yanmega
	470:["#edd4a3","#eac99b","cub","leafears","leaftail"], # Leafeon
	471:["#8ccbe2","#b7dcf2","cub","iceears","diamondhat","icetail"], # Glaceon
	472:["#635a85","#466593","bat","pinchers","sting","horns"], # Gliscor
	473:["#a97851","#91814a","heavy","tusks","pig","bluemask","shaggyback"], # Mamoswine
	474:["#d34e83","#517ece","floatingduck","billblue","paddles"], # PorygonZ
	475:["#76bc8d","#5884c3","dancer","bowl","heartblade","blades","headfin"], # Gallade
	476:["#4c6078","#967154","rock","rednose","redhat","moustache","satellites"], # Probopass
	477:["#545368","#595985","cyclops","fists","zigbelt","goldantenna"], # Dusknoir
	478:["#f4effb","#f8eeff","gown","icehorns","redbelt","kimono"], # Froslass
	479:["#e77644","#e8777e","spark","bolts"], # Rotom
	480:["#a3ccdf","#a8aabc","pixie","goldhat","laketails","rubychest"], # Uxie
	481:["#a4c9df","#b9b5b2","pixie","pinkhat","laketails","rubychest"], # Mesprit
	482:["#9cc8de","#bdbfab","pixie","bluehat","laketails","rubychest"], # Azelf
	483:["#304e83","#3d898b","dinosaur","timecrest","steelplates","diamondchest"], # Dialga
	484:["#e6d5e2","#eab8ce","titan","pearlplates","bladewings","longtail","pinkline"], # Palkia
	485:["#a44c32","#ba6944","heavy","helmet","vents","legarmor"], # Heatran
	486:["#ede9d7","#dce4e2","giant","goldmask","moss","beads"], # Regigigas
	487:["#666572","#545b65","centaur","blackwings","ribcage","goldmask"], # Giratina
	488:["#edce76","#9dceca","swan","moons","crescenthead"], # Cresselia
	489:["#8ed4e3","#95eedb","pixie","droplet","flippers"], # Phione
	490:["#64bfdb","#79d5df","pixie","feelers","rubychest","flippers"], # Manaphy
	491:["#313140","#493655","wraith","whiteplume","redcollar","claws"], # Darkrai
	492:["#f4f0e8","#e9f0ed","squat","meadow","flowers"], # Shaymin
	493:["#eeeeed","#f4df91","deity","haloaxis","goldhooves","longcrest"], # Arceus
}

var y = 1.17
var z = -0.53
var chest = -0.31
var width = 0.48
var accent: Color
var foliage: Color
var species_id: int

func head(h,front,w=0.96,height=0.78,depth=0.8):
	y = h
	z = front
	width = w*0.5
	b(0,h,front+depth*0.5,w,height,depth,c)

func pair(x,h,d,w,hh,dd,tint,angle=0.0,pitch=0.0):
	for s in SIDES:
		b(s*x,h,d,w,hh,dd,tint,s*angle,pitch)

func limbs(x,h,d,dx,dy,dz,w,tint):
	for s in SIDES:
		stalk(s*x,h,d,s*dx,dy,dz,w,tint)

func legs(x,h,back,tint):
	for d in [-0.27,back]:
		pair(x,h/2,d,0.28,h,0.32,tint)
		pair(x,0.085,d-0.03,0.31,0.17,0.38,dark)

func skirt_at(h,w,tint):
	for j in range(8):
		var a = j*PI/4
		b(sin(a)*w,h,cos(a)*w,0.45,0.58,0.19,tint,0,-0.37).rotation.y = a

func plume(x,h,d,tint):
	for j in range(3):
		b(x,h+j*0.19,d+j*0.13,0.43-j*0.11,0.32,0.34,tint,0,0.52)

func petals_at(x,h,d,tint):
	for j in range(5):
		bead(x+0.17*sin(j*TAU/5),h+0.17*cos(j*TAU/5),d,0.21,tint)
	bead(x,h,d-0.07,0.16,GOLD)

func insect_wings(tint,edge):
	for s in SIDES:
		for j in SIDES:
			b(s*0.72,y+j*0.37,0.24,0.64,1.09,0.17,edge,-s*j*0.83)
			b(s*0.74,y+j*0.37,0.14,0.48,0.86,0.07,tint,-s*j*0.83)

func chain(length,rad,tint):
	for i in range(length):
		var w = rad*(1.0-0.55*i/length)
		b(0,0.59+0.12*sin(i*0.83),0.47+i*0.29,w,w,0.41,tint if i%2==0 else tint.darkened(0.12))

func build_region(game,parent,id,shiny):
	g = game
	n = parent
	species_id = id
	rare = shiny
	var entry = DESIGNS[id]
	c = Color(entry[1 if shiny else 0])
	dark = c.darkened(0.35)
	pale = c.lerp(IVORY,0.48)
	accent = PINK if rare else RED
	foliage = Color("#8eba47") if rare else LEAF
	body(entry[2])
	for i in range(3,entry.size()):
		detail(entry[i])
	if id == 282:
		eyes(y+0.03,z-0.015,0.19,0,0.104)
	elif id == 376:
		eyes(y+0.01,z,0.47)
	elif id == 337:
		g.dot_eye(n,Vector3(0,y,z-0.02),0.17)
	elif id not in [344,355,356,374,377,378,379,415,442,462,477,486]:
		eyes(y+0.06,z,width*0.5,0,clampf(width*0.26,0.088,0.144))

func body(kind):
	match kind:
		"lizard","runner","fighter","upright","imp","child","dancer","bear","titan","giant","dragon","gorilla","golem","alien","penguin":
			var heavy = kind in ["titan","giant","gorilla","golem","bear","dragon"]
			var thin = kind in ["runner","dancer","fighter","alien"]
			var little = kind in ["imp","child"]
			var w = 1.15 if heavy else (0.55 if thin or little else 0.8)
			var h = 1.06 if heavy else (0.61 if little else 0.82)
			var lift = 0.57 if thin else 0.17
			b(0,lift+h/2,0.07,w,h,0.74,c)
			if thin:
				pair(0.17,0.36,0,0.19,0.72,0.22,c)
			feet(w*0.32)
			head(lift+h+0.21,-0.56,0.78 if thin else (1.09 if heavy else 0.94))
			if kind in ["gorilla","giant","golem"]:
				limbs(0.47,1,0,0.49,-0.61,-0.24,0.41,c)
				pair(0.97,0.33,-0.28,0.49,0.52,0.53,dark)
			elif kind=="alien":
				limbs(0.2,1.19,0,0.59,-0.58,0,0.16,c)
			else:
				arms(lift+h*0.59,w*0.6)
			if kind=="dragon":
				chain(4,0.54,c)
				b(0,y-0.16,z-0.09,0.64,0.24,0.37,c)
			if kind=="penguin":
				belly(0.56,chest,0.68,0.61,SNOW)
				pair(0.54,0.67,0,0.24,0.81,0.37,dark,0.58)
		"cub","hound","heavy","longbody","squat","turtle","beast","dinosaur","deity":
			var tall = kind in ["hound","dinosaur","deity"]
			var wide = kind in ["heavy","beast"]
			var h = 0.91 if tall else (0.41 if kind in ["squat","longbody"] else 0.64)
			var w = 1.24 if wide else 0.82
			var d = 1.88 if kind=="longbody" else 1.29
			legs(w*0.34,h,0.64 if d<1.5 else 1.09,c)
			b(0,h,0.19,w,0.84 if wide else 0.61,d,c)
			chest = 0.18-d/2
			var neck = kind in ["dinosaur","deity"]
			if neck:
				stalk(0,h,-0.25,0,0.96,-0.47,0.48,c)
			head(h+(0.96 if neck else 0.23),-1.22 if neck else -1.06,1.03 if wide else 0.86,0.69,0.81)
			if kind in ["beast","deity","dinosaur"]:
				chain(5,0.53,c)
		"round","tiny","chick","bird","raptor","gull","swan","pixie","floatingduck","wraith":
			var w = 0.73 if kind in ["chick","tiny","pixie"] else 1.03
			if kind in ["tiny","round","chick"]:
				head(w*0.5+0.14,-w*0.44,w,w,w*0.88)
				feet(w*0.29,GOLD if kind=="chick" else c)
			else:
				var h = 1.69 if kind=="swan" else 1.13
				b(0,0.72,0.09,w*0.77,0.71,0.91,c)
				if kind=="swan":
					stalk(0,0.68,-0.23,0,0.96,-0.26,0.31,c)
				head(h,-0.84 if kind=="swan" else -0.69,0.92 if kind=="pixie" else 0.78,0.71,0.7)
				if kind in ["pixie","wraith"]:
					arms(0.79,0.49)
				elif kind!="floatingduck":
					pair(0.19,0.29,0,0.15,0.36,0.18,GOLD)
					feet(0.19,GOLD)
				if kind=="raptor":
					wings(0.87,c,dark)
				if kind=="bird":
					pair(0.44,0.71,0.14,0.21,0.56,0.73,dark)
				if kind=="gull":
					pair(0.94,0.86,0,1.31,0.13,0.53,c,0.12)
				if kind=="wraith":
					skirt_at(0.49,0.49,BLACK)
		"worm":
			head(0.53,-0.88,0.79,0.76,0.72)
			for j in range(5):
				var h = 0.63-0.056*j
				var d = -0.05+0.32*j
				b(0,h*0.60,d,h,h*0.8,0.41,c)
				b(0,h*0.17,d,h*0.92,h*0.34,0.39,IVORY)
				b(0,h+0.07,d,0.13,0.19,0.13,GOLD,0,0.35)
			b(0,0.17,-0.52,0.71,0.27,0.65,IVORY)
		"dress":
			head(1.78,-0.45,0.82,0.66,0.73)
			b(0,1.19,0,0.42,0.58,0.39,SNOW)
			limbs(0.16,1.4,0,0.55,-0.63,-0.12,0.14,c)
			for j in range(4):
				var r = 1.26-0.24*j
				b(0,0.13+0.24*j,0.14-0.04*j,r,0.26,r*0.84,SNOW)
			b(0,1.76,-0.453,0.8,0.59,0.02,SNOW)
		"crawler","skater","bugdragon","crab","lobster","centaur":
			var high = kind in ["lobster","centaur","bugdragon"]
			head(1.14 if high else 0.57,-0.92,0.83,0.66,0.73)
			b(0,0.72 if high else 0.51,0.09,0.9,0.58,1.06,c)
			if kind=="bugdragon":
				chain(5,0.31,c)
			for j in range(3):
				var d = j*0.36-0.29
				var reach = 0.86 if kind=="skater" else 0.39
				limbs(0.31,0.57,d,reach,-0.46,d*0.56,0.11 if kind=="skater" else (0.3 if species_id==487 else 0.18),dark)
			if kind in ["crab","lobster"]:
				pair(0.64,0.63,-0.38,0.22,0.23,0.89,c)
				for i in SIDES:
					pair(0.69+i*0.16,0.69,-0.89,0.29,0.44,0.53,c,0.29*i)
		"cocoon","rock","shell","bite","orb","blob","sludge","slug","budbody","spring","bell","cloud","spark","balloon","blimp","disk","gong","clam","top","idol","cone","hood","cloak","skull","ghost","cyclops","gown":
			var floating = kind in ["orb","cloud","spark","balloon","blimp","bell","top","idol","skull","ghost","spring"]
			var w = 1.34 if kind in ["blimp","sludge","shell","idol","cyclops"] else 0.94
			var slim = kind in ["disk","gong"]
			head(1.34 if floating else 0.91,-0.21 if slim else -0.49,w,0.92,0.42 if slim else 0.98)
			if kind in ["sludge","blob","shell","slug","clam","cyclops"]:
				b(0,0.29,0.14,w+0.28,0.53,1.34,c)
			elif kind=="cocoon":
				b(0,0.45,0,0.73,0.31,0.76,c)
			elif kind in ["rock","bite","budbody","cone","hood","cloak"]:
				feet()
				b(0,0.34,0,0.74,0.44,0.7,c)
			elif kind=="spring":
				for i in range(6):
					b(0,0.12+i*0.14,0,0.41,0.06,0.39,STEEL,0.17)
			elif kind in ["ghost","gown","top","idol"]:
				skirt_at(y-0.53,0.39,c)
			elif kind=="cloud":
				pair(0.22,0.91,0,0.47,0.47,0.46,c)
			elif kind=="skull":
				skirt_at(0.77,0.35,dark)
			if kind in ["cyclops","skull"]:
				ring(0,y,z-0.03,0.22,BLACK)
				g.dot_eye(n,Vector3(0,y,z-0.05),0.19)
		"fish","shark","whale","longwhale","eel","heartfish","seal","walrus","ray","jet":
			var length_z = 2.39 if kind=="longwhale" else (0.49 if kind=="heartfish" else 1.31)
			var w = 1.36 if kind in ["whale","longwhale","walrus"] else 0.92
			head(0.86,-length_z/2,w,0.52 if kind=="ray" else 0.92,length_z)
			if kind=="eel":
				chain(6,0.49,c)
			elif kind in ["jet","ray"]:
				wings(0.89,c,dark)
			elif kind!="heartfish":
				pair(w*0.59,0.77,0.08,0.57,0.15,0.51,c,0.43)
				pair(0.23,0.91,length_z/2+0.14,0.61,0.21,0.43,c,0.57)
			else:
				pair(0.27,1.26,0,0.51,0.46,0.41,c,0.36)
			if kind in ["seal","walrus"]:
				b(0,0.42,0.23,w,0.51,1.43,c)
		"snake","serpent","skywyrm":
			head(1.91,-0.92,0.88,0.66,0.84)
			for i in range(11):
				var r = 0.58-i*0.023
				b(0.52*sin(i*0.65),maxf(0.28,1.69-i*0.28),-0.41+i*0.21,r,r,0.53,c,0.11*i)
		"moth","bat","moon","sun","magnet","ufo","saucer","tank","spirit","honey":
			head(1.04,-0.42,1.38 if kind in ["saucer","tank","ufo"] else 0.78,0.67,0.85)
			if kind in ["moth","bat"]:
				b(0,0.61,0,0.39,0.64,0.45,dark)
			if kind=="bat":
				insect_wings(VIOLET,c)
			if kind in ["saucer","magnet"]:
				bead(0,1,-0.44,0.38,SNOW)
				g.dot_eye(n,Vector3(0,1,-0.65),0.19)
			if kind=="tank":
				for i in SIDES:
					limbs(0.47,0.97,i*0.3,0.54,-0.71,i*0.39,0.44,c)
			if kind=="honey":
				for i in [-1,0,1]:
					var h = 0.69 if i==0 else 1.19
					bead(i*0.35,h,-0.22,0.59,c)
					eyes(h,-0.53,0.13,i*0.35,0.08)
			if kind=="spirit":
				b(0,0.27,0,0.67,0.54,0.51,FUR)
				fan(13,1.11,0,0.64,c,0.44)
				eyes(1.19,z)
		"polyp","stalker","trap":
			head(1.43,-0.49,1.09,0.73,0.98)
			b(0,0.66,0,0.31,1.12,0.27,dark)
			pair(0.29,0.19,0,0.73,0.22,0.46,c,0.37)
func detail(key):
	match key:
		"redbelly","redbib":
			belly(y*0.53,chest,0.57,0.49,accent)
		"paddles":
			pair(0.31,0.67,0.81,0.43,0.24,0.94,c,0,-0.53)
		"leafarms":
			pair(0.61,0.97,-0.08,0.19,0.28,1.09,foliage,0,-0.73)
		"longleaf":
			stalk(0,y+0.27,z+0.38,0,0.31,1.09,0.22,foliage)
		"redcollar":
			collar(y-0.35,0,0.46,accent)
		"treefan":
			for i in range(4):
				pair(0.31,0.69+i*0.27,0.91+i*0.19,1.03-i*0.17,0.17,0.52,foliage,0.42)
		"seeds":
			for i in range(3):
				pair(0.23,1.17-i*0.19,0.47,0.19,0.19,0.19,GOLD)
		"beak":
			b(0,y-0.06,z-0.13,0.26,0.16,0.39,GOLD)
		"fluffwings":
			pair(0.39,y-0.12,0,0.31,0.29,0.32,GOLD,0.47)
		"crest3":
			crown(y+0.46,z+0.37,3,GOLD if species_id==255 else accent)
		"firepants":
			pair(0.21,0.49,0,0.39,0.49,0.44,RED)
		"claws":
			for i in range(3):
				pair(0.41+i*0.09,y-0.69,-0.27,0.07,0.23,0.32,IVORY,0,-0.51)
		"ivoryplumes":
			pair(0.49,y+0.16,z+0.41,0.29,1.21,0.39,IVORY,-0.91,0.43)
		"wristfire":
			for s in SIDES:
				flame(s*0.48,0.91,-0.09)
		"cheekfins":
			for i in range(-1,2):
				pair(width+0.1,y-0.11+i*0.13,z+0.13,0.37,0.1,0.17,ORANGE,i*0.49)
		"sail","headfin","sharkfin":
			b(0,y+0.51,z+0.49,0.17,0.72,0.59,dark,0,0.32)
		"lowfin":
			b(0,0.81,0.84,0.21,0.84,0.86,pale,0,0.37)
		"bib":
			belly(y*0.52,chest,0.53,0.47,IVORY)
		"twinfin":
			pair(0.26,y+0.45,z+0.41,0.14,0.81,0.59,TEAL,0,0.38)
		"cuffs":
			pair(0.73,0.63,0,0.36,0.19,0.46,ORANGE)
		"darkmask","raccoon","mask","blackmask","bluemask":
			belly(y+0.06,z+0.004,width*1.89,0.29,BLUE if key=="bluemask" else Color("#454254"))
		"flearears","pointed","catears":
			ears(y+0.41,z+0.41,0.62 if key!="catears" else 0.36,dark)
		"tufttail","sickletail":
			tail(0.61,dark)
			bead(0,1.01,1.22,0.41,dark)
		"muzzle":
			b(0,y-0.12,z-0.1,0.43,0.23,0.32,pale)
			bead(0,y-0.07,z-0.28,0.12,BLACK)
		"darkmane":
			for i in range(3):
				pair(0.45,1.19-i*0.12,-0.24+i*0.34,0.34,0.83,0.51,BLACK,-0.43,0.39)
		"brushtail","overtail":
			b(0,1.04,0.96,0.71,0.69,1.32,dark,0,-0.67)
			if key=="overtail":
				b(0,1.56,0.19,0.84,0.33,1.71,IVORY)
		"zigzag":
			for i in range(4):
				pair(0.33,0.79,-0.31+i*0.31,0.64,0.22,0.31,IVORY if i%2 else FUR,-0.51)
		"brownspear":
			b(0,0.74,0.29,0.26,0.07,1.61,FUR)
		"browstripe","brows","goldbrows":
			pair(0.24,y+0.21,z,0.39,0.09,0.08,GOLD if key=="goldbrows" else FUR,0.38)
		"lowtail":
			b(0,0.51,1.49,0.28,0.23,0.91,c)
		"horn":
			b(0,y+0.43,z+0.14,0.14,0.45,0.19,IVORY,0,-0.41)
		"goldspines":
			spikes(0.93,0,5,GOLD)
		"fork":
			limbs(0,0.69,0.39,0.41,0.19,1.06,0.11,dark)
		"silk":
			fan(9,y,0,0.51,pale)
		"butterfly":
			insect_wings(GOLD,BLACK)
			pair(0.81,1.44,0.08,0.24,0.24,0.07,BLUE)
		"proboscis","longnose":
			b(0,y-0.07,z-0.34,0.11,0.11,0.79,c)
		"redband":
			belly(y+0.06,z+0.004,0.83,0.21,RED)
		"dustwings":
			insect_wings(LEAF,PINK)
			pair(0.77,1.43,0.08,0.22,0.22,0.08,RED)
		"antenna","feelers":
			limbs(0.17,y+0.29,z+0.34,0.21,0.53,-0.08,0.08,BLACK if key=="antenna" else c)
		"lily":
			b(0,y+0.41,z+0.61,1.43,0.14,1.26,foliage)
			b(0,y+0.51,z+0.61,0.48,0.13,0.51,dark)
		"bill","redbill","billblue":
			b(0,y-0.12,z-0.19,0.54,0.18,0.51,RED if key=="redbill" else (BLUE if key=="billblue" else GOLD))
		"sixfeet":
			pair(0.44,0.26,0.19,0.29,0.52,0.27,c)
		"webhands":
			pair(0.64,0.42,-0.14,0.39,0.14,0.43,pale)
		"pineapple":
			crown(y+0.77,z+0.64,4,foliage)
		"poncho","fringe","leafskirt","skirt","tutu":
			skirt_at(y*0.43,0.53,foliage if key in ["leafskirt","fringe","poncho"] else (ORANGE if key=="skirt" else SNOW))
		"acorn":
			b(0,y+0.39,0,1.11,0.31,1.06,STEEL)
			bead(0,y+0.63,0,0.25,FUR)
		"nose","rednose":
			b(0,y-0.07,z-0.19,0.37 if key=="rednose" else 0.17,0.33,0.56,RED if key=="rednose" else c)
		"darkpants","whitepants","redpants","greenlegs":
			pair(0.21,0.45,0,0.39,0.59,0.46,{"darkpants":FUR,"whitepants":SNOW,"redpants":accent,"greenlegs":LEAF}[key])
		"leaffans":
			for i in range(-1,2):
				pair(0.96,0.73+i*0.29,0,0.91,0.21,0.32,foliage,i*0.57)
		"longcrest":
			b(0,y+0.39,z+0.57,0.31,0.24,0.94,dark,0,-0.32)
		"bluebars":
			pair(1.21,0.91,0,0.23,0.14,0.57,BLUE,0.12)
		"pouchbeak":
			b(0,y-0.13,z-0.39,0.91,0.59,1.02,GOLD)
			b(0,y,z-0.91,0.9,0.04,0.03,FUR)
		"bluewings":
			pair(0.64,0.59,0.08,0.28,0.64,0.49,BLUE,0.36)
		"bowl","bob":
			b(0,y+0.31,z+0.37,1.09,0.34,0.98,BLUE if rare else LEAF)
			pair(0.47,y,z+0.42,0.18,0.55,0.69,BLUE if rare else LEAF)
		"redblade":
			b(0,y+0.36,z+0.06,0.12,0.66,0.37,accent,0,-0.4)
		"horns","steelhorns","icehorns":
			pair(0.34,y+0.53,z+0.39,0.14,0.57,0.22,IVORY if key!="horns" else accent,-0.56)
		"heartblade":
			b(0,0.92,-0.39,0.17,0.61,0.57,accent,0,-0.62)
		"brooch":
			b(0,1.23,-0.28,0.14,0.31,0.32,accent,0,-0.51)
			b(0,1.24,0.25,0.11,0.21,0.25,accent,0,0.45)
		"tailspurs":
			limbs(0.07,0.24,1.17,0.12,0.27,0.27,0.12,GOLD)
		"capgold":
			bead(0,y+0.36,z+0.39,0.34,GOLD)
		"falseeyes":
			pair(0.76,y+0.64,0.26,0.73,0.59,0.13,ORANGE,-0.5)
			pair(0.76,y+0.65,0.18,0.34,0.31,0.04,BLACK)
		"diamondwings":
			pair(0.76,y-0.31,0.31,0.84,0.84,0.13,accent,0.78)
			pair(0.76,y-0.31,0.22,0.69,0.69,0.06,c,0.78)
		"spots","sandspots","dorsalspots","backstuds":
			for i in range(3):
				pair(0.34,1.01 if key!="dorsalspots" else 1.32,-0.21+i*0.31,0.17,0.17,0.16,pale if key=="dorsalspots" else dark)
		"mushroom":
			b(0,y+0.39,z+0.37,1.39,0.21,1.07,foliage)
			b(0,y+0.57,z+0.37,0.89,0.27,0.79,foliage)
			bead(0,y+0.78,z+0.37,0.24,RED)
		"tailbulb":
			tail(0.71,foliage)
			bead(0,1.09,1.33,0.42,foliage)
		"blades","sickles":
			pair(0.63,y*0.57,-0.42,0.15,0.23,0.99,IVORY,0,-0.57)
		"redcrest","crest1","feather":
			plume(0,y+0.39,z+0.41,GOLD if key!="redcrest" else RED)
		"pig":
			b(0,y-0.09,z-0.09,0.42,0.24,0.21,PINK)
			pair(0.09,y-0.09,z-0.21,0.06,0.1,0.02,BLACK)
		"muzzlefur":
			pair(0.36,y-0.17,z-0.04,0.36,0.28,0.23,IVORY)
		"crownfur","whitecollar","ruff":
			collar(y-0.29,z+0.46,0.55,IVORY)
		"smallwings":
			pair(0.46,y,0.51,0.41,0.86,0.16,SNOW,-0.79)
		"goldmask":
			pair(0.21,y+0.21,z-0.01,0.51,0.14,0.09,GOLD,0.34)
		"clearwings":
			insect_wings(SNOW,STEEL)
		"bands":
			belly(y-0.29,z,0.51,0.12,GOLD)
		"halo":
			ring(0,y+0.69,0,0.26,GOLD)
		"shellwings":
			insect_wings(IVORY,FUR)
		"floppyear":
			pair(0.53,y+0.23,0,0.47,0.55,0.32,pale,0.71)
		"tinyfeet":
			feet(0.29,GOLD)
		"speakers","disks","monkeyears":
			for s in SIDES:
				bead(s*width,y+0.36,z+0.24,0.43,c)
				ring(s*width,y+0.36,z,0.15,dark)
				bead(s*width,y+0.36,z+0.04,0.19,BLACK if key=="speakers" else PINK)
		"mouth","widemouth":
			b(0,y-0.24,z-0.04,width*1.55,0.43,0.09,BLACK)
			pair(0.23,y-0.1,z-0.11,0.11,0.14,0.05,IVORY)
		"pipes":
			for i in range(-2,3):
				b(i*0.29,y+0.48,z+0.47,0.23,0.63,0.25,c,-i*0.39)
				bead(i*0.41,y+0.77,z+0.47,0.26,GOLD)
		"knot":
			bead(0,y+0.49,z+0.36,0.36,c)
		"blackgloves","fists":
			pair(0.69,0.54,-0.21,0.51,0.49,0.54,BLACK if key=="blackgloves" else dark)
		"collarblack":
			collar(y-0.39,0,0.47,BLACK)
		"palms":
			pair(1.04,0.79,-0.42,0.71,0.81,0.34,ORANGE,0.29)
		"balltail":
			stalk(0.29,0.38,0,0.51,0.45,0.31,0.07,BLACK)
			bead(0.99,1,0.37,0.7,c)
		"slabfeet":
			feet(0.44,dark)
		"creamface","whiteface":
			belly(y,z+0.004,width*1.65,0.5,SNOW if key=="whiteface" else IVORY)
		"pufftail":
			tail(0.72,c)
			crown(1.23,1.23,3,IVORY)
		"purplecollar":
			collar(y-0.23,z+0.46,0.54,VIOLET)
		"gems":
			pair(width*0.5,y+0.06,z+0.015,0.31,0.31,0.04,STEEL,0.78)
		"rubychest","core","diamondchest":
			b(0,y*0.56,chest-0.06,0.29,0.29,0.14,BLUE if key=="diamondchest" else RED,0.78)
		"blackdress":
			skirt_at(0.41,0.43,BLACK)
		"jawtail":
			for i in SIDES:
				b(0,1.14,0.91+i*0.29,0.66,1.56,0.29,BLACK,0,i*0.32)
				for j in range(3):
					bead(0,1.11+j*0.29,0.91+i*(0.17+j*0.09),0.19,IVORY)
		"helmet","bluehelmet":
			b(0,y+0.32,z+0.31,width*2.2,0.37,0.94,BLUE if key=="bluehelmet" else STEEL)
		"vents":
			pair(width*0.81,y-0.16,z-0.01,0.14,0.17,0.04,BLACK)
		"steelplates","armor","plates","orangeplates":
			for j in range(3):
				pair(0.53,0.61+j*0.23,0.04,0.32,0.19,0.89,ORANGE if key=="orangeplates" else STEEL)
		"bellyplate":
			belly(0.73,chest,0.79,0.94,STEEL)
		"steeltail","longtail":
			chain(5,0.61,c)
		"turban":
			collar(y+0.36,z+0.42,0.36,IVORY)
			bead(0,y+0.49,z+0.42,0.43,IVORY)
		"redhat":
			b(0,y+0.39,z+0.41,1.07,0.31,0.94,accent)
			bead(0,y+0.64,z+0.41,0.34,accent)
		"beadbelt":
			collar(0.67,0,0.41,GOLD)
		"thundercrest","thundercone":
			crown(y+0.53,z+0.51,5,GOLD)
			b(0,y+0.69,z+0.48,0.43,0.93,0.49,GOLD)
		"yellowstripe":
			b(0,y+0.14,z-0.01,0.15,0.46,0.05,GOLD)
		"legtufts":
			pair(0.31,0.31,-0.31,0.41,0.36,0.49,GOLD)
		"rabbitears":
			pair(0.38,y+0.62,z+0.32,0.24,0.91,0.21,RED if species_id==311 else BLUE,-0.46)
		"plus","minus":
			pair(0.32,y-0.11,z-0.026,0.23,0.22,0.04,RED if key=="plus" else BLUE)
			pair(0.32,y-0.11,z-0.05,0.17,0.04,0.02,IVORY)
			if key=="plus":
				pair(0.32,y-0.11,z-0.05,0.04,0.17,0.02,IVORY)
		"lighttail":
			bead(0,0.62,0.63,0.47,GOLD)
		"bow":
			pair(0.13,0.69,-0.37,0.26,0.24,0.14,GOLD,0.77)
		"curledhair":
			collar(y+0.28,z+0.41,0.48,VIOLET)
		"rosehands":
			petals_at(-0.71,0.76,-0.17,accent)
			petals_at(0.71,0.76,-0.17,BLUE if not rare else BLACK)
		"crownleaf":
			crown(y+0.46,z+0.31,3,dark)
		"diamond":
			b(0,y-0.23,z-0.04,0.19,0.19,0.06,BLACK,0.78)
		"whiskers","moustache":
			limbs(0.12,y-0.1,z-0.06,0.64,-0.24,-0.13,0.09,IVORY if key=="moustache" else GOLD)
		"bluecap":
			b(0,y+0.27,0,0.98,0.38,1.38,TEAL)
		"goldfin":
			b(0,y+0.58,0,0.16,0.51,0.56,GOLD,0,0.47)
		"teeth":
			for i in range(-2,3):
				b(i*0.14,y-0.19,z-0.02,0.11,0.14,0.07,IVORY)
		"starmark","goldmark":
			bead(0,y+0.26,z,0.17,GOLD)
		"whitejaw":
			belly(y-0.24,z,width*1.94,0.39,IVORY)
		"hump":
			bead(0,1,0.44,0.56,LEAF)
		"volcano":
			pair(0.31,1.23,0.39,0.61,0.78,0.73,FUR)
			pair(0.31,1.64,0.39,0.43,0.07,0.47,BLACK)
		"rings":
			for s in SIDES:
				ring(s*0.63,0.79,-0.41,0.16,BLUE)
		"coal":
			bead(0,0.84,0.39,0.97,BLACK)
		"smoke":
			for i in range(3):
				bead(sin(i*3.9)*0.23,1.33+i*0.31,0.39+i*0.17,0.51+i*0.1,SNOW)
		"pearl":
			bead(0,y+0.56,z+0.37,0.51,PINK)
		"blackpearls":
			collar(y+0.31,z+0.41,0.29,BLACK)
		"curltail":
			ring(0.61,0.93,0.76,0.34,c)
		"swirls":
			for s in SIDES:
				ring(s*0.26,y+0.06,z-0.01,0.13,RED)
		"longears":
			pair(0.39,y+0.61,z+0.41,0.31,0.89,0.29,c,-0.39)
		"jawline":
			belly(y-0.17,z-0.02,width*1.91,0.06,BLACK)
		"lenses","redlenses":
			pair(width*0.53,y+0.08,z+0.03,0.36,0.33,0.07,RED if key=="redlenses" or species_id==330 else LEAF)
		"stripedtail":
			chain(5,0.43,c)
			pair(0.23,0.61,1.76,0.59,0.13,0.52,RED,0.72)
		"cactus":
			pair(0.69,0.83,0,0.36,0.99,0.34,dark,-0.79)
			for j in range(3):
				pair(0.51+0.19*j,0.72+0.19*j,-0.17,0.13,0.24,0.13,BLACK)
		"goldcrown":
			crown(y+0.61,0,4,GOLD)
		"strawhat","witchhat":
			b(0,y+0.39,z+0.39,1.49,0.14,1.21,dark)
			for j in range(3):
				b(0.09*j,y+0.54+j*0.19,z+0.41,0.89-0.24*j,0.23,0.81-0.23*j,dark,-0.21)
		"cloudwings":
			for j in range(3):
				pair(0.49+j*0.29,y-0.16+0.13*(j%2),0.21,0.56,0.53,0.61,SNOW)
		"redslash":
			b(0,0.67,-0.33,0.23,0.87,0.07,accent,-0.69)
			b(0.27,y+0.06,z+0.01,0.19,0.66,0.03,accent,0.37)
		"saber":
			b(0.22,0.61,1.82,0.21,1.02,0.31,RED,0.71)
		"fangs":
			pair(0.19,y-0.31,z-0.04,0.1,0.42,0.12,IVORY)
		"goldspots":
			for j in range(4):
				bead(0.42,0.46,0.53+j*0.21,0.16,GOLD)
		"crescent":
			for j in range(-3,4):
				bead(-0.41*cos(j*0.69),y+0.69*sin(j*0.69),0,0.39,c)
		"sunbeams":
			fan(9,y,0,0.64,GOLD)
		"zigline":
			pair(0.46,0.86,0,0.03,0.13,1.21,TEAL)
		"goldcrest":
			crown(y+0.44,0,3,GOLD)
		"goldstar":
			fan(5,y+0.59,z+0.24,0.25,GOLD)
		"bluebands":
			pair(0.29,y-0.19,z,0.23,0.11,0.06,BLUE)
		"pinkeyes":
			for j in range(4):
				ring((j-1.5)*0.22,y,z-0.01,0.093,PINK)
				g.dot_eye(n,Vector3((j-1.5)*0.22,y,z-0.04),0.08)
		"cannons":
			pair(0.73,y*0.74,-0.36,0.49,0.47,0.96,dark)
			pair(0.73,y*0.74,-0.85,0.29,0.31,0.05,BLACK)
		"petals":
			fan(8,y,0,0.61,PINK,0.42)
		"gills":
			for j in range(4):
				pair(0.54,0.79,0.22*j,0.51,0.11,0.16,IVORY,0.34)
		"ragged":
			spikes(1.41,-0.28,3,STEEL)
		"ribbons":
			limbs(0.34,y+0.16,z+0.29,0.68,-1.28,0.55,0.14,PINK)
		"peacock":
			for j in range(-2,3):
				b(j*0.31,0.71,1.76,0.29,1.11,0.14,BLUE if j%2 else PINK,-j*0.49)
		"zigbelt":
			pair(0.19,0.54,-0.34,0.47,0.11,0.08,RED,0.53)
		"zipper":
			belly(y-0.14,z-0.02,0.56,0.073,GOLD)
			bead(0.26,y-0.21,z-0.06,0.11,GOLD)
		"maskbones":
			belly(y,z+0.01,0.81,0.65,IVORY)
		"wraps":
			for i in range(3):
				b(0,0.49+i*0.19,0,1.41,0.11,1.03,pale)
		"palmwings":
			for j in range(3):
				pair(0.91,1.29,0.13+j*0.43,1.71,0.14,0.39,foliage,0.36-j*0.18)
		"bananas":
			pair(0.19,y-0.46,z+0.09,0.21,0.42,0.17,GOLD,0.39)
		"leafcap":
			b(0,y+0.34,z+0.29,0.97,0.19,1.06,foliage)
		"ribbon":
			b(0,0.49,0,0.34,0.96,0.1,RED)
		"scythe":
			b(0.44,y+0.41,z+0.29,0.17,0.94,0.33,TEAL,-0.51)
		"floppyblue":
			pair(0.51,y-0.09,z+0.43,0.23,0.81,0.23,dark,-0.37)
		"blacktail":
			tail(0.71,BLACK)
		"cracks":
			pair(0.31,y+0.19,z-0.01,0.49,0.17,0.03,BLACK,0.35)
		"flippers":
			pair(0.59,0.31,0.11,0.69,0.18,0.46,c,0.32)
		"tusks":
			pair(0.32,y-0.31,z-0.16,0.16,0.79,0.19,IVORY,0.36,-0.51)
		"icehair":
			collar(y+0.39,z+0.41,0.51,SNOW)
		"seashell":
			pair(0.32,y-0.21,z-0.02,0.26,0.19,0.07,VIOLET)
		"stonefins":
			pair(0.54,y,0,0.26,0.89,0.46,dark,-0.44)
		"redspot":
			bead(0.46,0.98,-0.17,0.18,RED)
		"pinklip":
			bead(0,y-0.07,z-0.08,0.19,PINK)
		"crescentwings":
			for i in range(5):
				pair(0.56+i*0.24,1.18+0.64*sin(i*0.68),0.21+i*0.13,0.38,0.71-i*0.11,0.17,accent,-0.49+i*0.26)
		"prongs":
			chain(3,0.44,c)
			crown(0.86,1.31,3,STEEL)
		"metalclaws":
			for j in range(3):
				pair(0.89+j*0.11,0.36,-0.76,0.1,0.43,0.22,STEEL,0,-0.44)
			if species_id==375:
				limbs(0.49,1,0,0.54,-0.46,-0.63,0.36,c)
		"spike":
			b(0,y-0.29,z-0.21,0.21,0.19,0.59,IVORY)
		"cross":
			for s in SIDES:
				b(0,y,z-0.06,1.19,0.16,0.12,STEEL,s*0.59)
		"rocks":
			pair(0.69,1.26,0,0.62,0.61,0.72,FUR)
		"icepikes":
			for i in range(3):
				pair(0.44,1.64-i*0.21,0.19+i*0.27,0.29,0.86,0.26,pale,-0.52,0.48)
		"dotH","dotCross","dotRing":
			for i in range(7):
				var x = (0 if i==6 else (-0.21 if i<3 else 0.21))
				var h = 0.0 if i==6 else (i%3-1)*0.19
				if key=="dotCross":
					x = 0 if i<5 else (0.19 if i==5 else -0.19)
					h = (i-2)*0.139 if i<5 else 0.0
				if key=="dotRing":
					x = 0.22*sin(i*TAU/6) if i<6 else 0
					h = 0.22*cos(i*TAU/6) if i<6 else 0
				bead(x,y+h,z-0.036,0.094,RED if key=="dotRing" else GOLD)
		"steelarms":
			pair(0.89,0.65,0,0.47,0.93,0.53,BLACK,0.34)
		"delta":
			b(0,y-0.24,z-0.03,0.22,0.22,0.06,BLUE if species_id==380 else RED,0.78)
		"orcafins":
			pair(1.18,0.77,0.04,1.29,0.22,1.17,c,0.23)
			for i in range(4):
				pair(1.66,0.89,i*0.26-0.36,0.57,0.14,0.19,SNOW)
		"redlines":
			pair(1.14,0.93,0.09,1.21,0.04,0.11,RED,0.21)
		"ridge":
			spikes(1.74,0.16,6,IVORY)
		"ringmarks":
			for j in range(3):
				ring(0.51*sin((j+1)*1.22),1.22-j*0.45,-0.29+j*0.41,0.16,GOLD)
		"streamers":
			limbs(0.31,y+0.31,z+0.37,0.52,0.53,0.98,0.14,c)
		"starhat":
			fan(5,y+0.26,z+0.32,0.56,GOLD)
		"streamtags":
			pair(0.69,y+0.18,0,0.19,0.62,0.07,TEAL)
		"helix":
			for i in range(7):
				pair(0.49+0.19*sin(i*1.16),1.21-i*0.16,0,0.14,0.27,0.16,TEAL,cos(i*1.16))
				pair(0.49-0.19*sin(i*1.16),1.21-i*0.16,-0.12,0.13,0.27,0.16,c,-cos(i*1.16))
		"sprout":
			b(0,y+0.51,z+0.43,0.09,0.37,0.1,FUR)
			pair(0.19,y+0.71,z+0.43,0.47,0.13,0.21,foliage,0.56)
		"shellback":
			b(0,0.83,0.29,1.07,0.46,1.14,FUR)
		"chin":
			b(0,y-0.23,z-0.04,0.67,0.19,0.14,GOLD)
		"bushes":
			pair(0.28,1.21,0.26,0.59,0.53,0.89,foliage)
		"island":
			b(0,1.13,0.26,1.71,0.31,1.57,FUR)
			b(0,1.33,0.26,1.78,0.14,1.6,foliage)
			b(-0.39,1.64,0.47,0.28,0.79,0.29,FUR)
			for j in range(3):
				b(-0.39,1.99+j*0.21,0.47,1.23-0.31*j,0.31,1.09-0.22*j,foliage.lightened(j*0.08))
				b(0.31+j*0.19,1.47,0.11*j,0.23,0.37+j*0.14,0.31,STEEL)
		"firetail":
			tail(0.63,c)
			flame(0,1.09,1.23)
		"goldbands","whitebands":
			pair(0.39,0.99,0,0.32,0.14,0.41,GOLD if key=="goldbands" else SNOW)
		"firehair":
			for j in range(-1,2):
				flame(j*0.21,y+0.39,z+0.34)
		"buttons":
			pair(0.19,0.51,-0.34,0.13,0.13,0.06,SNOW)
		"trident":
			b(0,y+0.29,z-0.03,0.12,1.09,0.14,GOLD)
			pair(0.31,y+0.39,z-0.05,0.11,0.78,0.11,GOLD,-0.49)
			b(0,y-0.07,z-0.1,0.47,0.18,0.28,GOLD)
		"bladewings":
			pair(0.79,0.97,0.24,0.36,1.36,0.23,STEEL,-0.79)
		"tuft","curlcrest","curlystem":
			b(0,y+0.49,z+0.47,0.13,0.47,0.14,dark,-0.36)
			if key!="tuft":
				ring(0.21,y+0.76,z+0.41,0.15,dark)
		"buckteeth":
			pair(0.084,y-0.29,z-0.19,0.15,0.23,0.08,IVORY)
		"paddletail":
			b(0,0.79,0.69,0.74,1.29,0.24,FUR,0,0.61)
		"starend":
			stalk(0,0.68,0.69,0.76,0.52,0.39,0.09,BLACK)
			bead(0.81,1.26,1.08,0.25,GOLD)
			for j in range(4):
				var a = j*PI/2
				b(0.81+0.19*sin(a),1.26+0.19*cos(a),1.08,0.12,0.21,0.12,GOLD,-a)
		"blackboots","greenboots":
			pair(0.29,0.21,-0.21,0.39,0.41,0.41,BLACK if key=="blackboots" else TEAL)
		"spikyhair":
			crown(y+0.56,z+0.51,5,BLACK)
		"bud":
			pair(0.13,y+0.49,0,0.33,0.56,0.27,foliage,0.48)
		"rosehair":
			petals_at(0,y+0.43,z+0.26,SNOW)
		"leafcape":
			pair(0.32,0.78,0.39,0.63,1.12,0.23,foliage,-0.36,0.31)
		"shorttail":
			chain(3,0.41,c)
		"shield","fortress":
			b(0,y,z+0.06,1.43 if key=="fortress" else 1.04,1.03,0.11,Color("#545664"))
			pair(0.44,y+0.06,z-0.01,0.09,0.89,0.09,STEEL)
			if key=="fortress":
				for j in range(-2,3):
					bead(j*0.29,y+0.54,z,0.19,STEEL)
					bead(j*0.21,y-0.31,z,0.14,IVORY)
		"spikes":
			spikes(1.29,0.07,4,STEEL)
		"leafcoat":
			for j in range(3):
				skirt_at(0.43+j*0.21,0.43-j*0.04,foliage.darkened(j*0.12))
		"flowers":
			petals_at(-0.43,y+0.19,z-0.04,PINK)
		"orangewings":
			insect_wings(ORANGE,IVORY)
		"beehive":
			for j in range(4):
				b(0,0.19+j*0.16,0,1.39-j*0.13,0.17,1.29-j*0.13,GOLD if j%2 else BLACK)
		"crownred":
			crown(y+0.49,z+0.31,3,GOLD)
			bead(0,y+0.32,z,0.17,RED)
		"stripeears":
			ears(y+0.47,z+0.36,0.59,BLUE)
		"squirrel":
			for j in range(6):
				bead(0.54+0.41*sin(j*0.6),0.47+j*0.27,0.52,0.58,c)
				bead(0.54+0.41*sin(j*0.6),0.47+j*0.27,0.22,0.19,BLUE)
		"float","lifering":
			collar(y-0.36,z+0.31,0.59,GOLD)
			if key=="lifering":
				pair(0.43,0.91,0.13,0.26,1.13,0.36,GOLD)
		"laketails":
			limbs(0.1,0.66,0.28,0.59,0.11,0.55,0.085,c)
			limbs(0.69,0.77,0.83,0.19,0.52,0.21,0.08,c)
			pair(0.88,1.29,1.04,0.26,0.26,0.15,c,0.78)
			pair(0.88,1.29,0.95,0.13,0.13,0.05,RED,0.78)
		"twintails":
			limbs(0.13,0.61,0.29,0.56,0.28,1.13,0.21,c)
			pair(0.69,0.89,1.42,0.31,0.32,0.34,pale)
		"cherry":
			stalk(0,y+0.49,0,0.77,-0.41,0,0.06,LEAF)
			bead(0.79,y+0.07,0,0.39,c)
		"pinkcrest":
			crown(y+0.49,0,3,PINK)
		"goldline":
			pair(0.39,y,0,0.11,0.91,1.09,GOLD)
		"twinpalms":
			limbs(0,0.64,0.36,0.97,0.69,0.34,0.18,c)
			pair(0.99,1.39,0.69,0.42,0.39,0.43,IVORY)
			for i in range(-1,2):
				pair(0.99+i*0.24,1.66-abs(i)*0.11,0.69,0.22,0.28,0.23,IVORY)
		"cloudhat":
			pair(0.13,y+0.51,0,0.39,0.34,0.43,SNOW)
		"yellowcross":
			for s in SIDES:
				b(0,y-0.14,z-0.06,0.35,0.09,0.04,GOLD,s*0.78)
		"strings","ribbons4":
			limbs(0.21,0.94,0,0.18,-0.76,0,0.07,BLACK)
			pair(0.39,0.17,0,0.21,0.21,0.16,GOLD,0.78)
			if key=="ribbons4":
				limbs(0.43,0.97,0,0.54,-0.76,0,0.13,accent)
		"bentears":
			b(-0.31,y+0.67,0,0.26,0.94,0.26,c,0.31)
			b(0.46,y+0.41,0,0.67,0.28,0.27,c,-0.39)
		"wool":
			pair(0.29,0.31,0,0.42,0.36,0.49,IVORY)
			pair(0.49,y+0.81,0,0.37,0.42,0.36,IVORY)
		"rubies":
			for i in range(-1,2):
				bead(i*0.21,y-0.29,z,0.14,RED)
		"redtail":
			b(0,0.81,0.74,0.91,0.49,0.61,RED,0,0.56)
		"springtail":
			for i in range(4):
				ring(0.54+i*0.13,0.69+i*0.18,0.71,0.19,dark)
			bead(1.01,1.46,0.71,0.39,SNOW)
		"cord":
			ring(0,y+0.59,0,0.28,RED)
			pair(0.41,y-0.29,0,0.09,0.63,0.12,IVORY,0.52)
		"creamstripe":
			b(0,y+0.32,z+0.47,0.27,0.17,1.09,IVORY)
		"greenbuttons":
			fan(8,y,0,0.56,dark)
			bead(0,y-0.23,z,0.19,LEAF)
		"handles":
			b(0,y+0.53,0,0.84,0.13,0.23,dark)
			pair(0.69,y,0,0.34,0.73,0.37,c)
		"redrings":
			for s in SIDES:
				ring(s*0.24,y+0.06,z-0.03,0.16,RED)
		"bonsai":
			for i in range(-1,2):
				bead(i*0.31,y+0.81-abs(i)*0.19,0,0.42,LEAF)
		"jester":
			b(0,y+0.46,0,0.72,0.29,0.66,TEAL)
			bead(0.31,y+0.71,0,0.21,SNOW)
		"egg":
			bead(0,0.47,z-0.05,0.39,IVORY)
		"note":
			b(0,y+0.59,0,0.11,0.66,0.13,BLACK)
			bead(0.18,y+0.86,0,0.33,BLACK)
		"wisps":
			for i in range(9):
				bead(0.73*sin(i*TAU/9),1.11+0.73*cos(i*TAU/9),-0.22,0.21,LEAF)
		"headjets":
			pair(0.54,y+0.17,z+0.38,0.34,0.33,0.81,c)
		"dreadlocks":
			pair(0.42,y-0.19,0.39,0.19,0.84,0.21,BLACK,0.41)
		"hippo":
			b(0,y-0.11,z-0.12,0.84,0.39,0.36,pale)
			pair(0.23,y,z-0.31,0.14,0.12,0.03,BLACK)
		"pinchers":
			limbs(0.39,y-0.14,0,0.54,0.11,-0.36,0.17,c)
			for i in SIDES:
				pair(0.91+i*0.14,y,-0.51,0.21,0.36,0.53,c,0.31*i)
		"sting":
			for j in range(6):
				bead(0.54*sin(j*0.4),0.61+j*0.26,0.61+0.61*sin(j*0.71),0.34,dark)
			bead(0.51,1.91,0.19,0.31,RED)
		"cheeks":
			pair(0.37,y-0.1,z-0.02,0.23,0.19,0.11,ORANGE)
		"cheekspikes":
			pair(0.44,y-0.09,z+0.23,0.43,0.13,0.19,dark,0.43)
		"throat":
			bead(0,0.99,-0.39,0.44,RED)
		"redclaws":
			pair(0.49,0.83,-0.34,0.09,0.15,0.64,RED,0,-0.32)
		"vines":
			for j in range(3):
				limbs(0.17,0.58,0,0.41+j*0.19,-0.31,j*0.19,0.12,foliage)
		"pinkline":
			pair(0.46,y,0,0.05,0.14,1.31,PINK)
		"buttertail":
			pair(0.34,0.96,0.89,0.42,0.89,0.17,PINK,-0.68)
		"neonwings":
			pair(0.63,y,0,0.61,1.01,0.14,BLUE,0.44)
		"branchhands":
			limbs(0.31,0.89,0,0.54,0.32,0.08,0.24,TEAL)
		"shaggy":
			for j in range(3):
				skirt_at(0.59+j*0.31,0.64-j*0.08,c)
		"feathercrown":
			crown(y+0.54,0,5,RED)
		"magnets":
			pair(0.81,y,0,0.46,0.49,0.48,STEEL)
			pair(1.13,y,0,0.31,0.16,0.17,BLACK)
			for i in SIDES:
				pair(1.31,y+i*0.17,0,0.19,0.14,0.41,RED if i==1 else BLUE)
		"goldantenna":
			b(0,y+0.57,0,0.11,0.58,0.11,GOLD)
			bead(0,y+0.88,0,0.21,GOLD)
		"tongue":
			b(0,y-0.29,z-0.39,0.44,0.17,0.94,PINK,0,-0.43)
		"drill":
			for i in range(3):
				bead(0,y+0.16,z-0.16*i,0.33-i*0.09,STEEL)
		"vinesuit":
			for i in range(7):
				b(0,0.42+i*0.21,0,1.34,0.12,0.99,dark,0.11*sin(i)).rotation.y = 0.18*sin(i)
		"redfingers":
			pair(0.99,0.33,-0.57,0.41,0.16,0.21,RED)
		"blackstripes":
			for j in range(3):
				belly(0.47+j*0.26,-0.32,1.12,0.09,BLACK)
		"plugtails":
			limbs(0.21,0.61,0.41,0.74,1.21,0.24,0.12,BLACK)
			pair(0.96,1.87,0.64,0.24,0.28,0.24,RED)
		"flames":
			for s in SIDES:
				flame(s*0.49,0.99,0)
		"triangles":
			pair(0.23,y-0.09,z-0.03,0.14,0.14,0.04,RED,0.78)
		"doublewings":
			for j in SIDES:
				pair(0.87,y-0.31,j*0.36,1.47,0.09,0.34,STEEL,0.12)
		"leafears","iceears":
			pair(0.41,y+0.56,z+0.44,0.27,0.83,0.19,foliage if key=="leafears" else TEAL,-0.62)
		"leaftail","icetail":
			b(0,0.99,1.01,0.43,1.13,0.19,foliage if key=="leaftail" else BLUE,0,0.51)
		"diamondhat":
			b(0,y+0.31,z-0.03,0.41,0.41,0.07,TEAL,0.78)
			pair(0.51,y-0.09,z+0.13,0.17,0.91,0.14,TEAL,0.23)
		"shaggyback":
			pair(0.59,0.78,0.21,0.41,1.14,1.29,FUR)
		"satellites":
			pair(0.84,y,-0.04,0.34,0.41,0.34,STEEL)
			pair(0.84,y,-0.26,0.19,0.19,0.21,RED)
		"redbelt":
			b(0,0.63,0,1.01,0.18,0.96,RED)
		"kimono":
			pair(0.54,0.74,0,0.37,0.81,0.29,SNOW,0.43)
		"bolts":
			for j in range(3):
				limbs(0.31+j*0.33,1.03+j%2*0.38,0,0.33,0.38 if j%2==0 else -0.38,0,0.11,BLUE)
		"goldhat","pinkhat","bluehat":
			var hat = {"goldhat":GOLD,"pinkhat":PINK,"bluehat":BLUE}[key]
			b(0,y+0.29,z+0.37,1.03,0.37,0.87,hat)
			if key=="pinkhat":
				pair(0.54,y,z+0.34,0.31,0.73,0.34,hat)
			if key=="bluehat":
				plume(0,y+0.46,z+0.31,hat)
		"timecrest":
			crown(y+0.47,z+0.47,3,STEEL)
			for i in range(4):
				pair(0.43,1.69-i*0.21,0.13+i*0.37,0.23,0.89,0.27,STEEL,-0.76,0.67)
		"pearlplates":
			pair(0.63,1.21,0,0.57,0.64,0.67,IVORY)
			pair(0.63,1.21,-0.36,0.31,0.32,0.17,PINK)
		"legarmor":
			for d in [-0.27,0.64]:
				pair(0.44,0.29,d,0.52,0.41,0.54,STEEL)
		"moss":
			pair(0.59,1.26,0.13,0.49,0.48,0.66,LEAF)
			pair(0.34,0.21,0,0.49,0.24,0.56,LEAF)
		"beads":
			for j in range(3):
				pair(0.31,1-j*0.21,-0.34,0.16,0.16,0.11,[BLUE,RED,GOLD][j])
			for j in range(4):
				bead(0,y-0.21+j*0.14,z-0.04,0.09,BLACK)
		"blackwings":
			limbs(0.23,0.76,0.41,0.94,1.39,0.09,0.32,BLACK)
			for i in range(3):
				pair(0.73+i*0.29,1.27+i*0.36,0.51,0.72,0.21,0.21,BLACK,-0.36)
				pair(1.06+i*0.29,1.14+i*0.36,0.51,0.19,0.21,0.19,RED)
		"ribcage":
			for j in range(3):
				b(0,0.49+j*0.18,-0.49,0.99,0.09,0.12,GOLD)
		"moons":
			for i in range(7):
				pair(0.67+0.36*sin(i*0.83),0.57+i*0.21,0.19,0.19,0.28,0.14,PINK)
		"crescenthead":
			pair(0.31,y+0.39,z+0.26,0.19,0.71,0.23,GOLD,-0.64)
		"droplet":
			stalk(0,y+0.29,0,0.41,0.56,0.09,0.13,c)
			bead(0.51,y+0.79,0,0.31,c)
		"whiteplume":
			plume(0,y+0.39,0,SNOW)
			b(0.31,y+0.71,0,0.86,0.23,0.27,SNOW,0.43)
		"meadow":
			for j in range(4):
				pair(0.22,0.77,-0.39+j*0.31,0.58,0.49,0.36,foliage.lightened(0.04*j),0.27)
		"haloaxis":
			for i in range(16):
				var a = i*TAU/16
				b(sin(a)*1.07,1.23+cos(a)*0.89,0.16,0.47,0.12,0.19,GOLD,-a)
			pair(1.06,1.23,0.13,0.26,0.26,0.27,LEAF,0.78)
		"goldhooves":
			for d in [-0.27,0.64]:
				pair(0.29,0.12,d,0.32,0.24,0.37,GOLD)

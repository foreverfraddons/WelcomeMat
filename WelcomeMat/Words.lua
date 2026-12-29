-- Words and number puzzles for the minigames (Puzzles.lua). Made by a script: the order of DAY is the order of the days.
local W = WelcomeMat
local B = {}
W.Bank = B
-- one a day, the same for everybody: only ever add at the end, and raise B.V when the list changes (then the days start anew)
B.V = 1
B.DAY =
  "GLYPH CLAWS WITCH PELTS SMOKE CRYPT BEAST SPARK VENOM TIGER GLOVE BREAD GUILD SPICE MACES DRUMS QUAKE WORGS HIVES FLAIL HIDES SQUID FLAGS GNOME " ..
  "HONOR SMELT VIPER GHOUL GLADE RENEW HAKKA FLUTE CURSE CLOTH MAIEV OPALS IDOLS THORN CLOAK LUNAR HYDRA KNIFE STONE BLADE STING COAST BANDS SNAKE " ..
  "TOMBS TAUNT SHARK TROLL SWARM FROST CORAL HERBS TROUT SHOTS JINDO ANVIL CRABS RUINS CHAOS GNOLL MAGES LIGHT MAGMA TOTEM SIEGE ASHES SMITE AGATE " ..
  "PEARL EAGLE CLAMS RINGS SHOCK PARTY TOPAZ SWAMP RUNIC GUARD CHIEF SPIKE ELVES MIGHT PARRY MELON TOADS WORLD LANCE WANDS ARENA SHIPS SNARE BLOOM " ..
  "SKILL LEECH TRIBE BOOTS CHARM QUEST BLAST RELIC TUSKS STEWS RUNES EARTH GRUUL BACON QUEEN AERIE SCOUT ROGUE WRATH KINGS HORNS STEEL WIGHT HYENA " ..
  "TORCH TOWER GATES DREAM HORDE JAINA SKULL HEALS MINES AMBER BOATS GIANT TUNIC SLEEP ROBOT SATYR MOTES TITAN FEAST TANKS LEVEL HEART AZURE MOUNT " ..
  "BARON ARROW AGGRO HORSE CIDER WATER STORM RIDER DUNES EMBER SCALE ROBES ISLES BEARS PEONS HARPY CAVES SWORD SEALS LORDS FLAME BOOTY SOLAR STAFF " ..
  "MAGNI RIFLE BOMBS TALON TENTS DRUID BONES BLESS PROWL ROOTS LINEN REALM SPEAR DRAIN BLOCK BLAZE WHELP DWARF DRAKE MARSH PLATE FERAL RAIDS BOARS " ..
  "CAMPS GOLEM GRUNT CTHUN HUMAN OGRES DANCE CROWN NIGHT ARMOR FORGE ABYSS OCEAN SLASH SHARD VALOR CLANS ELDER SAILS RAVEN MASKS GEARS BRIAR UTHER " ..
  "DEMON ELUNE DODGE GROVE FANGS TREES "
-- hidden in the grid
B.FIND =
  "ALCHEMY ARATHI ASHENVALE AZSHARA BADLANDS BANDAGE BARRENS BLACKSMITH CENTAUR COOKING COPPER CROCOLISK CROSSROADS DARNASSUS DEADMINES DESOLACE DRUID DUROTAR DUSKWOOD ELIXIR ENGINEER FELWOOD FERALAS FIREBALL " ..
  "FISHING FROSTBOLT GADGETZAN GNOLL GNOMEREGAN GOLDSHIRE GRYPHON HARPY HEARTH HERBALISM HOGGER HUNTER INNKEEPER IRONFORGE KARGATH KOBOLD KODO LINEN MAGE MARAUDON MINING MITHRIL MOONGLADE MOUNT " ..
  "MULGORE MURLOC OGRE ONYXIA ORGRIMMAR PALADIN PEACEBLOOM PORTAL POTION PRIEST QUILBOAR RAGEFIRE RAGNAROS RAPTOR RATCHET ROGUE RUNECLOTH SATYR SCORPID SHADOWMELD SHAMAN SILITHUS SILVER SILVERLEAF " ..
  "SPIDER STEALTH STONARD STORMWIND STRATHOLME SUMMON TALENT TANARIS TAUREN TELDRASSIL THISTLE THORIUM THRALL TOTEM TROLL ULDAMAN UNDERCITY WARLOCK WARRIOR WESTFALL WHELPLING WYVERN ZEPPELIN "
-- (may not appear in a grid by accident; written one letter further)
B.NOT = "GVDL TIJU DVOU EJDL DPDL OJHH GBHH SBQF OBAJ TMVU XIPS QPSO LJLF DPPO UJUT BOBM QJTT UXBU KJAA QFOJT"
-- sudoku, 81 squares from the top left: a number is given, a letter is hidden (a = 1 ... i = 9). Each has exactly one solution.
B.SUD = {
  {
    "eh1cbi6d79f48eg123gcbd1f9e88e924c7fa62759ac84a436785ib49e1cbhgf21f7hedci3ghi64b1e",
    "h76b1eid3i5ah4c6g2423i76ehaf123h7d9e53h1id26ggd956ba38ahef3972dcf4gb1859bi7deh3a6",
    "debfic78173i81be6dha67459bc37156db9hb4ei7h1c69fhcb1dg5527ah6cd9a8d23if5g69cde781b",
    "416h9e7b32c817d69e9e76cbahd36eg819d212d56937hghibd3e16hdaief2cge9cd2786a67bcahd5i",
    "61e3d8bi7cdh279a56b9gfa5cdh5hcaid67b9g156bh34462g8391e7ci8efd21854i2a7fca2f43gehi",
    "84ab5c69g3gea9fd8b9fbhg4ec11h6db5cg97e963h21d23diag8ef627ch1ide4ahef97235i3742a68",
    "cf9g8d5a27d5a2cfi81826ie7dchbfed91cgd13bgfi859573ahb642984513gf5c1h67dbi6gdic2h51",
    "gcha9426eed1f287ciib6gc5a8dfedh1i3bgh732df9eaa92c578464h59gcf1b2fg4h15933195f24gh",
    "65h24ga391b739fed83i4e81g6bhgbi35daf54a6g2893i3f8a4b574fegbci81g19d68cbebhcae967d",
    "c24697815a96dehb378g5acbfid58a2dfcgi7c258i1d66497ac5h2deh9f1g232f3hg4ieai1g32e4fh",
    "b48fg3e19ea9bh4g63fgc5ai28dc9bg6ehd1de6h913271hg4cbi56i6a35847bgbe94613h8cd1b76ie",
    "h91d725365d6ic1h2gg23e6hd916aeg9cbd8b841e6cg9i3gb8dfa5162h4i7ecdeh317i6bc79fb5a8d",
    "6cgi48eba4befc1hi7i81gb5643g92chd16eef3ai7b841d8b5fcg93a4h697e287iea24362ef4gci18",
    "f7heaci42ai4g82ef33beidf78aehad792cf94bf3h1g5gcfa2549hde3891f272fgc54819819bf73e4",
    "9c7a6e8b4h1f4b379edeb97hcafafi75243h28364915ge7dh31bf9798cafed2cd5b9gfha6ba58d9g3",
    "dhb6cg95a59ghbad3f6aci5dbg8c69eah7db824cgi6157ea46b89cic57hf12db7814e3691df2i3587",
    "723d9f1eh8d6aec7ibi518bg36d1i7ecbd8fefbgh4913dc89f1b75c15b7hf4968dc195b72gif4e83a",
    "bg346158i1ie2gh34f46h59ca2ge21f37hi4g491heb63c8fibdg519cg84bfaef5bcaid7hh147569c2",
    "7aic8bfd5fheg9db31c2461e9gh8ib4571f35g6b3a8i41d3i6h7522fheg3da9d37a29e8fi5ah4f3b7",
    "a8gf2eicd492ahcf5763594ga28268dc17i591c576hdbe7dhi231f8e1bfi4gccdi75hb6172f3adeh9",
    "7fa893e4bb8i56dc173debg1h69ichdbea7f5ag98623d6b4317ihe8gb639d5adi6a587b31ec74bfi8",
    "7h546c9ab9a2e7h634436iabeghhf3be97d15bdgh1c9fai7c462hef49a3ehbg3g862d159be1h9g463",
    "14fe782cihbi14365gec7b69418f8d9c217e2a38eg9dfi754af82cg5b68a3i4cf17id58bdihcb5gfa",
    "g4c1f892e62e794caha89bc54gfb6751984c83a64b7e9eidc8ga6b9e6d7cb81cg2heaf9dda892f5cg",
    "1h43276eic2gi5f1h4e69hdacg24c5a98gbfhgf23ei4a2i167dh3574h5fib13ia348be67feb71cd98",
    "213gf8diegfed1ibch9h452c6a71d7che92f53ba968g469hbgd3ea32afd758i45ih3a76b8gf95b143",
    "i634h721e8g5ib1643dabcefg89c8g542i61bi1g6he3d6ed1c9hb71d867539bgbihac4e653fb9dag8",
    "28ic5d7facfd7i1bheg1ef2hci4agb58ifd3de32af879f98d731e2536h4bia7i27af543884193g5bf",
    "f5ghi13429a8dcb7febc45fghi1dhb9g651cag93d5b8f563ab8479h26ga39e4cd568ia2ggia2546c8",
    "6cbhg4a5i5daifc2789h7e21d3612ifd7ehc35hba96477f4ceh92a87f495ca2b1egc689ddi31h2g6e",
    "1c84i65b74b9h5gcf1g5623a8idf825197d3i7d36hba5e1cgb4f8i86eidc1gbb9gah54c634a6gbi5h",
    "bd693egh1h19b6g3e473ea8d629c8d5ga9f26g1c9b8dei5bfd8137ai3defb7he27813d9fd6hgbi513",
    "24537918fha36e2g4969g8daecbdchi6e2g156b7a8cidig14bchfeg2ia8f4ec18fe3d927c542i7f18",
    "72d538i163i6bg1e8d5h164i32g9138b47fe6gei1c8dbbd87efai34fic8g25aa3bd9ef78he71f2dci",
    "cg498ab56f5b7dchiai1h526dc77294f8c15hc6baeigd1deci76h2b9g8ed16358afcbg494631795bh",
    "9ad68c2eg6b8d751i3gc5b91f8dbicefh4g1581g429c64gfa39eb836i8bd71ea42ceghf9heg91634b",
  },
  {
    "49aebcg865bgfh143ichfd7i5ab1db93gh658f9b5dc71gech16ib4b3dgfea9h9ahcd2fegf7e198b4c",
    "2a6h9g354hied3b16743gefa2ihghdi1e63bi6cb4hega521c76d8iceh1b9gdffd27hcia5ag9f5d8bc",
    "h1edc7i6bfbi85ag4ccg4bfihe1a8f5g243ii526d3a7hgdcaihf255i7ch6badd61ib53h72c871deif",
    "gae3682idcihdgb1e6dbf9aehgca5cbh4gf927iecf41hh6d1973beih275c64a5c76daihbf418bi53g",
    "igbf5438ah4ec9abg66318bge9debf983a4778dafbic5ca94gehfbdegbcif1h1ihedf7232fc71h4e9",
    "bf15igdch4h5a32g6ig9c4f8aebaeih23fg48bgf41e93c46ge928a9gdb8eca66ah3gdi2553biafhdg",
    "d1hi6ebgcibfc784eag534ba8i6cdbg165hiafeh4icb7hg9be316d2h719d6ce59dfc27a8fcae87i4b",
    "4a5gc8b69bc81fi574gifdebhac8g459fcb1cebh4a6igaf9b73d8ee2gfadic8ih1cb5gd66d39hg152",
    "hgif1e4c214bi83gf55fcdgb81ibi4351f78fh12dgei33eg8fi24ag38ab49ef9begcfahdd1f5ihcb7",
    "26icgd1h5e43haib67g18befi34a74f98e2ccef1bg84i98bdc5fgad9a7f2ceh6cg5hadi2h2ei4cg1f",
    "1gd6h935bfc5dbahi72i8e3gdfadhgia3fbeiefhdb173c2agf594h7621ihecde193gd2hf84c2e671i",
    "a27c46ehih95b1gd63fcd59ha7b71fihe32d3ehd6bg919db17c8e6dh9gbaf35eg16c9bdhbfchedia7",
    "fid1e8b733ebgdifh11783b64eid2e9gacfhiafd8c725837bfei1d58cfigad2bf95a4h37g4ahcb5if",
    "cgdi5ah62f2h34g9aei1e86b4cgahcb9fe7d742e83f915fi1gd2hc8c6g2ea4i2i7dah35fde1fcigbh",
    "df7ae3bih59a87b4fcc2hdi67518a62cie74i4ega83bfg32564haif5d3bai8gagc98efdbbhifdg1c5",
    "b35a7fhi4h9ab54fgc7d6c9h2e1a5i62gd38cgbhdai6e684ecigabe6g4hc1bi4a3ifbe8g92h7ae34f",
    "cfi5bh471agd3ifehb8be4g13f9983b571dfed2faigch71fhdci2ef3a984be7b9873e6ad4ega6bhic",
    "gb8cde619f5cigadhba4i2fh73eehg1cib46dfa5bg3989326hdaegb9fh1ceg4h1d7e29fc375d9fhb1",
    "1d5cbg86i2g3fihd1e69h1e4cg2gbfecai4hic148bfe7584g6i231c5ibafghdh67idea23dabhg359f",
    "4egai8b6ccahb6d75i6ibg53h41526dcg9ahgh46aie3bic1e8bf74h4ei71cbf2f3h4eai7ag9cb6d8e",
    "dc6hbeig1ahg3d92e69eb71f8cdhic2gafdee6498cga2bg1ef4cihc48a9be67g156384bif29degah3",
    "6e2g9h14cg8dc12feicai4fehb7afehbigcdd276e391hi381d7bf5hd1eg63ibeic28adgfb769c45h1",
    "3faid7bh57hi5f24acd5b8ca697hieba43gfa4c6g5ib86bg3hied1b1hd56gc9eg4193hfbicf7b8a5d",
    "6b73hid1e8e1dfg32i9cd1b5hf7bghi1fe43a9c254f78d6egc81ibg1i5dc2hf5h26gaicdc4fh9bgea",
    "5143ghf2ic2f59dga89ghbafedc16542ihcg4iga8cbf5hcb6eg19d741i6ec8b2ec84a9gffh9gcbd5a",
    "haibf54gcdf3gh1i5b2gei3461h6eadbhc97c8d17ibfeibg653ahd59h3dfgbaa42597hcf7c68ab54i",
    "bdi1358gfa5f9hg2dc73hf4bi5afigb1dc853h45i67abebah7c4f9d7bce1f9hhf5dbi1cgia3g68e24",
    "gc21hd9efe14figc2hhife3bdga3deg681i2i8g2ace6dfb145i8c72538gafdia7ic4f28ed6hi25ga3",
    "a2h5cf9dgedi8gbfc1gf3ia4behdaf35igh28egb413f993b7fhe1d68e42gai3b9a68c4gec741ieh2f",
    "1b5gihdcfch76dae29f4ice2h7ab9cah764ede89c67ab7afe2439hi6ahg32ed5gbdf918ch34ba5ifg",
    "19chb7ed6ebd6ia3g8fh7cd5a293dfi1hgeb95bdg6ha3718ecbif4bcegfi4ha8fiae423747ab8c6i5",
    "57bfidc186c9h1bdegdahecg2f9i2g3d658ahe6a29gc43dag85i2f1ic4e86g2g8dbf3aiebf5i7ahd3",
    "hfb47ce9a7c4aie8bfaie62hdcg9a683g2d5248e163gi3egbd9fahfg3ihd1ebd817e2ifc5bicf1g84",
    "h3d629ga5792ceadh66e1g48ib3ibcda7efh5afhib3dg4g8ef3a9bch917fb5d2d79h56caafebc48gi",
    "de823179f2ci6g8edaa7fiedb3h6iadhbcgeg853i64ab3dbga568i8fc5d9abg514h27ifci2g1fch5d",
    "87a54ifcbe93hfbd716dba3gehib6h3ea7i4dcibg8ae61eg49f3bhi8efa32d7ga49beh6cc2f7h49a5",
  },
  {
    "c5641bgihdhief7bc1b7ac9h5d6gad6ech2ihi5bg4fac6bc1h9dge14h9bfc5gefbgcai84937hde1fb",
    "da92e7h3f8bga3f9def5chd9gb1ide68cagbcfadg25h9b7hia5cfd1idc6hbe7gc6521dihehb79dfa3",
    "di6h72aeccg214ehf9a8e3figbdb4c5hgf9a8egi1fdc2faid235gheb8gcdiaf961behc47g3df9abh5",
    "hiba67cd5gd3985bafe1f4bcgih13degh9fb6eicab487bh7fida5cd2ehc1fgi9g1bef8cd3fh74ie2a",
    "cbhadef9g65ai7cb8dd9gbf8e3aiae4b7hf37cdehfa2i8fb31ig4ee7c8i2dafb4i65acg8ah6gcd95b",
    "ci8fdg5abf25i81g3d7dacbei68hegbafdic4c9gehfb11fb4c98e7e738iba4f2afe7dchi9hd1f3bge",
    "eh2agcf49i1g4bfehc63di852ga8ia3ebdf7dgefi1hc22f3hd719ecdfeaigbh7eh2cdia6ab9gf83e4",
    "864bc1iegeiahfgcbd3bg5di6ha4h2a9egc6acifg25487ef3h4b1i678dbcaiei1cge8df2bd5ia6hgc",
    "85d17bi3f1c94fhbegfb7i3ehadgdbe9cfh1iacfhd57b568b1gcdicifhd1g25b7ace94f8d8egb6aic",
    "ed619c28gag9hbefdcb8cdg651id573hb1i6cfh5aig2d9bagfdhcehcdfe1ig2gi52ch4faf1bi473eh",
    "if72de3h1ehd1ic62gab3fh7e4ibgh3e9a6dfe9d2a8gccda7fhi5b7cb51fd9hdifhc2gae815igdbc6",
    "fhica2dg5ae47hic6bgcbdefi8acfhig1ebdbd1h65gic97ebdc81f49fa3g2ehe2cf9had7h1752d63i",
    "gac962e4hbfihde1g3h5d31gib66bhei3ga4i3g1hdbf5edagbfc8id9e2g8fcac7f45ah9bah2fcid57",
    "78i14efcbf152hc9dg3bdgf9h15idahb657cegfi3a4b8bchegdafi4i36e2ghaaf7cih2edh52dagc9f",
    "e7a29f8dc3fh14giebi2d8ecfg1d37if51bhfa9db8e37hebgcadif2i368dgaeg4feabchi18e3gi2fd",
    "5bfaidhgcd37bhf9aeihaceg4b6ge39bhfd11ib4fc58g6d8e7123iha9gdecfb27dfc915hcf58abgid",
    "6hicb1g5de1c94gb8f4bgfe893ac6bdhe1i7iga23fhdehe47aicfbbc8af45giaif5734bhgdehibf13",
    "d5afb7i8c7ibh5c1fdh369daebga6ebg84c92dh3ief71cg9d1fb5hfa4ghbc9eihce6d7ab5bgaci8d6",
    "f2a5hdi7ccdeb7ih6ag9h6c1bedbh4g9ecaf5cfabhdig9agd6358bh6bidga351g9ceb6d8de3h1f72i",
    "e6bc8g94a4ga2fi5h3ich4ea6gbg5ih1d3b628cf95gadfadgc2hiec2g548afi896abc4egadeigfbch",
    "eha39bgdfcb6dg1ihe4i7h56ac2gd92c5hf18cef19b7d1fb7d835iig8ebd6acb5cafgdih6adihc5bg",
    "fd1chiegb3gifeb18d58b1dg96cdbh975fcaa65d3hg2iicgbfahdeg1de2fc98b9fhac4e78ecgi421f",
    "fdbi7eachc7eh16bi4ahi2cd5gfia7dh3fbee6dg29ha38b3f5agdi2che4g9fa79acfh45b45fai2c8g",
    "efd17928ccg1h2e6diih2cf47eadbh6eaciga53gihdf2697dcbha5bce9dfagh71fe8c9bdh49ba7ecf",
    "4c2e8gfiah76baic4e5i1fc4gbhadcig2hefgeih4fa326bh1ec97dif47b85acba736ed8ichedi1b6g",
    "9b3a7hef4ga5i64b8cdhfec2g19hfib4aceg54bgh3aif1c7f9ed2hbi4he76cafgac2ihd5ceh4a6ig2",
    "6gibch5add18ige2cfbcefda7i8hd37efiba5bf3a948gg9adhbf5cah459736bc52af4hgiifg8b3ade",
    "c6h92eda77abfhdiecdi5gca6b8ega3fbhd9f2i14hgc5hd3e7i1fb2c7h1f5idi864ecb71aedbigch6",
    "f24e7i38a8gia3d56b53ahbfigd1dfgibhceci54haf2gghbf5c4a94ec2a87ifiagcfebdhb6894ga5c",
    "e7d6hiacb9facbg4he2hc1d5igfc9h51fgbdd1bgc865ife7dibc18gbihfa54cadfb5389gh3ei742fa",
    "56g28aicda3bgd9ehfhd95f3gb1d8cigfa5bg2eachf499af4ebh732ihc1gdfe3g4fi5bahfea8b43ig",
    "a7dhe6ibcc8ebidag6ibf37184e7ca5d2fihefhicg2a44ib6ahe3g81g4fi3e2b59ghcdfaf4cabe78i",
    "d1cfb5h7ief9hga43bbgh3idae68begcfi1dicg1dhbfe14fi52chgc845fi7bag52dacf98fia2h7e43",
    "gdbi3hfaeai3f5b74heh6ag4ic2fadebgc8ih29dfc1e7ce7hia4b6bf534ih7ad7a2hfe9c9chg152fd",
    "db5c1ifghahcgfe2dii76h241e3hedic1g6bb1ifh743e36g4ebih1giaed83b65c2agf89dfdhb9ceag",
    "bi7hdecf13e876aidbad639bgh5f74a5h2cii2adcgh56ehcf2id1gh3ib1feg4d1beg3fih7fe9hda2c",
  },
}

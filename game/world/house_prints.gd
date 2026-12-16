extends RefCounted
## Small, original silkscreen illustrations made from inline paths. All
## lodgings share the same cached paper material for any given illustration.
static var papers:Dictionary={}

static func art(key:String)->String:
	match key:
		"coast":
			return """<rect width="200" height="240" fill="#7cbfc4"/>
<circle fill="#ffe9ab" cx="65" cy="69" r="43"/>
<path fill="#e8a95b" d="M0 108L28 104 49 132 99 102 144 88 200 109V240H0Z"/>
<path fill="#287077" d="M0 127Q57 147 83 130T200 113V240H0Z"/>
<path fill="#123747" d="M0 190L71 137 200 146V240H0Z"/>
<path fill="#e7d2a0" d="M0 204L58 156H200V194L42 172ZM0 235L98 182H127L23 240Z"/>
<path fill="#b43a2e" d="M64 149L74 103Q78 80 103 79H200V182L111 171Z"/>
<path fill="#fff0bb" d="M89 98H125L136 119H81Z M146 98H170V119H146Z M178 98H200V119H178Z M68 139L112 144H200V154H111L68 147Z"/>
<path fill="#403842" d="M70 154L113 163H200V189L113 180Z"/>
<circle cx="101" cy="131" r="9" fill="#ffd360"/><circle fill="#efe2b2" cx="131" cy="179" r="10"/><circle fill="#efe2b2" cx="180" cy="184" r="12"/>
<path fill="#1d5047" d="M13 148L22 67 7 81 3 56 20 48 0 48V33Q14 27 27 40L41 15 38 36 65 32 42 52 61 64 35 60 27 147Z"/>"""
		"station":
			return """<rect width="340" height="200" fill="#ed945b"/>
<circle fill="#fcda81" cx="214" cy="80" r="65"/>
<path fill="#854650" d="M0 121L37 81 71 88 93 61 199 101 210 89 272 77 340 98V200H0Z"/>
<path fill="#fdd49d" d="M24 90H314V164H24Z"/><path fill="#792f32" d="M14 91L47 62H289L325 91Z"/>
<path stroke="#215657" stroke-width="29" stroke-linecap="round" d="M49 124V163M99 124V163M145 124V163M193 124V163M241 124V163M289 124V163"/>
<circle cx="169" cy="67" r="31" fill="#245157"/><circle cx="169" cy="67" r="25" fill="#feecbd"/>
<path stroke="#94332e" stroke-width="5" fill="none" d="M151 61L169 67 182 53"/>
<path fill="#24403d" d="M0 162H340V200H0ZM14 163V54L0 68V26L18 34 25 9 36 33 64 27 45 48 67 69 26 56 29 162ZM307 165L314 48 294 67 275 69 295 43 264 34 291 28 313 34 308 5 327 32 340 22V70L324 53 320 166Z"/>
<path stroke="#e68c42" stroke-width="4" d="M0 177H340M0 189H340"/>"""
		"night":
			return """<rect width="340" height="200" fill="#241729"/>
<path fill="#dc4338" d="M0 159 L45 80 68 91 115 58 155 83 220 42 276 114 324 55 340 61V200H0Z"/>
<circle fill="#fda13b" cx="192" cy="95" r="79"/>
<circle fill="#ffe197" cx="192" cy="95" r="67"/>
<path fill="#e5773b" d="M0 138 L29 97 60 89 71 108 89 92 118 95 148 68 179 89 196 120 227 110 262 119 303 92 340 102 V200H0Z"/>
<path fill="#a22e3c" d="M0 119 L37 86 54 96 81 115 134 127 160 148 205 140 241 119 309 86 340 71V200H0Z"/>
<path fill="#4b2334" d="M0 141 L33 74 49 141 131 167 213 163 267 141 318 114 340 126 V200H0Z"/>
<path fill="#21172b" d="M0 155 L30 114 37 153 114 143 130 118 139 106 142 87 136 78 135 60 141 71 154 53 166 31 172 34 161 54 161 62 178 62 170 70 166 91 175 99 213 114 225 129 239 138 263 132 273 123 273 137 264 146 242 149 217 143 212 150 233 159 235 165 255 168 272 163 307 142 340 131V200H0Z"/>
<path fill="#532745" d="M144 109L159 82 157 104 175 111 167 118 180 140 153 117 143 146Z"/>
<g fill="#ffd582"><circle cx="151" cy="70" r="2"/><path d="M52 13L55 23 65 26 55 28 52 39 50 28 40 26 50 23Z M298 19L300 26 307 28 300 30 298 37 296 30 290 28 296 26Z"/><circle cx="21" cy="66" r="2"/><circle cx="103" cy="17" r="2"/><circle cx="260" cy="42" r="2"/><circle cx="313" cy="45" r="1.6"/></g>"""
		"citrus":
			return """<rect width="200" height="240" fill="#f8e1a2"/>
<circle cx="130" cy="81" r="48" fill="#e86337"/>
<path fill="#de9343" d="M0 108 L39 78 71 102 102 92 147 128 200 98V240H0Z"/>
<path fill="#7e9b69" d="M0 95 Q51 100 90 128L121 127 172 95 200 91V240H0Z"/>
<path fill="#436b53" d="M0 163 Q90 127 200 143V240H0Z"/>
<path fill="#357061" d="M41 144V62L16 75 35 44 9 44Q28 20 47 35L38 10 59 32Q88 22 94 44L65 40 84 64 57 52 51 146ZM173 134L181 79 162 88 174 73 151 73Q158 60 180 64L177 46 188 61 200 52 200 91 190 75 179 137Z"/>
<path fill="#fcf1c4" d="M68 151V129L101 106 138 129V151Z"/><path fill="#b4492b" d="M63 131L101 99 144 129 137 131 101 112 67 134Z"/>
<path fill="#28505a" d="M77 137H87V145H77Z M96 134H106V152H96Z M116 137H126V145H116Z"/>
<path fill="#e9ad5b" d="M100 153 Q145 164 102 180T145 240H75Q47 198 88 178 T100 153Z"/>
<g fill="#215c51"><circle cx="20" cy="164" r="32"/><circle cx="52" cy="155" r="20"/><circle cx="165" cy="163" r="31"/><circle cx="197" cy="148" r="26"/><circle cx="42" cy="210" r="45"/><circle cx="172" cy="217" r="49"/></g>
<g fill="#ff9721"><circle cx="17" cy="159" r="10"/><circle cx="51" cy="153" r="7"/><circle cx="157" cy="158" r="9"/><circle cx="179" cy="144" r="6"/><circle cx="27" cy="185" r="10"/><circle cx="53" cy="198" r="13"/><circle cx="17" cy="224" r="17"/><circle cx="151" cy="190" r="13"/><circle cx="181" cy="210" r="14"/><circle cx="149" cy="231" r="15"/></g>"""
		"blossom":
			return """<rect width="200" height="240" fill="#ffe9b9"/>
<path fill="none" stroke="#694626" stroke-width="6" d="M21 237Q54 138 97 112L136 23M75 135L68 63M108 86L171 89"/>
<path fill="#246a52" d="M40 193 Q66 168 110 212Q77 226 40 193ZM54 162Q5 136 16 95Q53 117 54 162ZM68 69Q15 69 29 29Q62 28 68 69ZM74 88Q56 36 91 15Q110 44 74 88ZM126 77Q145 14 184 24Q179 67 126 77ZM147 88Q196 87 195 147Q153 135 147 88Z"/>
<circle cx="94" cy="157" r="44" fill="#e65d19"/><circle cx="101" cy="152" r="37" fill="#ff8b1b"/>
<circle cx="132" cy="113" r="29" fill="#f96913"/><ellipse cx="140" cy="101" rx="7" ry="4" fill="#ffb645"/>
<path fill="#27704e" d="M92 117Q44 128 44 85Q77 83 92 117ZM94 115Q106 86 143 103Q128 122 94 115Z"/>
<g fill="#fffef2"><circle cx="62" cy="64" r="14"/><circle cx="81" cy="67" r="13"/><circle cx="74" cy="52" r="12"/><circle cx="68" cy="77" r="12"/><circle cx="130" cy="38" r="11"/><circle cx="146" cy="35" r="11"/><circle cx="139" cy="51" r="11"/></g>
<g fill="#e98317"><circle cx="70" cy="65" r="7"/><circle cx="138" cy="40" r="6"/></g>"""
		"terrace":
			return """<rect width="200" height="240" fill="#f0a846"/>
<path fill="#236979" d="M18 224V97Q21 38 100 10 Q177 37 182 97V224Z"/>
<circle cx="106" cy="81" r="36" fill="#c7d8bd"/>
<path fill="#e7b351" d="M18 137L71 132 136 95 182 121V225H18Z"/>
<path fill="#b43e27" d="M18 121L92 151 182 114V225H18Z"/>
<path fill="#251c3b" d="M18 146V224H182V158Q138 191 18 146Z"/>
<path fill="#fbdf99" d="M65 205V175Q71 147 102 153T132 175V205Z"/><path fill="#337878" d="M77 205V181Q101 155 119 181V205Z"/>
<path fill="#4e8947" d="M34 171V81Q42 70 49 81V148H54V117Q59 105 67 117V153Q67 162 49 162V171Z M143 191V125Q150 108 158 125V152H165V141Q174 126 176 141V159Q176 166 158 166V191Z"/>
<path fill="#ee6b2f" d="M21 166H62L54 205H30ZM135 182H166L163 205H139Z"/><path stroke="#ffce75" stroke-width="7" d="M21 174H62M136 189H165"/>"""
		"pottery":
			return """<rect width="200" height="240" fill="#fece88"/>
<circle cx="96" cy="98" r="86" fill="#ed9355"/>
<path fill="#bd572c" d="M0 182H200V240H0Z"/>
<path fill="#29615c" d="M73 119V55H64V41H128V55H120V96Q167 137 127 187H60Q20 137 73 96Z"/>
<path fill="#328679" d="M80 52H104V105Q145 140 105 187H63Q34 142 80 105Z"/>
<path stroke="#f1b654" stroke-width="7" fill="none" d="M56 125L75 142 95 125 112 142 133 125M62 111H128M56 157H132"/>
<path fill="#513648" d="M11 200L21 179 13 174V167H63V174L52 179 66 200 57 219H20Z"/>
<path fill="#f9d796" d="M123 147H177L165 158Q195 166 188 189L178 216H123Q98 165 133 158Z"/>
<path stroke="#28807b" stroke-width="8" d="M117 179H187M119 197H186"/>"""
		"cassette":
			return """<rect width="200" height="240" fill="#223057"/>
<circle cx="133" cy="68" r="51" fill="#df4c61"/>
<path fill="none" stroke="#feca4a" stroke-width="11" d="M78 126C21 145 165 237 179 202S87 209 106 171 44 146 21 185"/>
<g transform="rotate(-17 93 96)"><rect x="16" y="56" width="161" height="99" rx="12" fill="#eab076"/><rect x="23" y="62" width="147" height="86" rx="6" fill="#15152a"/><path fill="#44cece" d="M27 69H166V119H27Z"/><path fill="#e34257" d="M27 76H166V86H27Z"/><rect x="42" y="88" width="110" height="27" rx="14" fill="#26253f"/><circle cx="57" cy="101" r="10" fill="#fca451"/><circle cx="138" cy="101" r="10" fill="#fca451"/><path fill="#c5816d" d="M48 146L54 126H139L146 146Z"/></g>"""
		"diner":
			return """<rect width="200" height="240" fill="#1d214b"/><circle cx="98" cy="84" r="58" fill="#ec4f7b"/>
<path fill="#3b366b" d="M0 91H20V60H48V111H68V84H82V128H126V68H156V32H178V95H200V240H0Z"/>
<path fill="#241a32" d="M0 156H200V240H0Z"/><path fill="#e77738" d="M12 166L20 127 143 101 190 114 179 162Z"/><path fill="#eadfbe" d="M26 163V127L149 110 173 117V163Z"/>
<path fill="#146273" d="M30 135L102 126V153H30ZM107 125L131 121V162H107ZM137 121L152 119 168 122V154H137Z"/>
<path stroke="#f75776" stroke-width="9" d="M11 132L151 108 187 116M20 159L109 158M130 159H179M28 199L158 189M47 222L112 214"/>
<path stroke="#ffe6a6" stroke-width="5" d="M114 43V99M86 84L148 58M86 66L148 42M27 181H97"/>
<path fill="#38bace" d="M68 184L106 179H174L157 187Z M12 217L78 208 42 218 10 220Z"/>"""
		"radio":
			return """<rect width="200" height="240" fill="#258894"/>
<circle cx="100" cy="85" r="76" fill="#f39450"/>
<path fill="#ed416b" d="M0 96H200V109H0ZM0 119H200V150H0ZM0 155H200V240H0Z"/>
<path fill="#483461" d="M0 131L49 170 83 161 131 187 166 137 200 115V240H0Z"/>
<path fill="#1f2442" d="M0 147L34 188 72 201 110 175 154 188 200 145V240H0Z"/>
<path stroke="#ffe1a1" stroke-width="5" fill="none" d="M60 220L100 68 140 220M87 122L123 164 68 201H135L77 164 114 122ZM73 37Q38 71 73 104M86 51Q66 70 86 90M127 37Q162 71 127 104M114 51Q134 70 114 90"/>
<circle cx="100" cy="69" r="8" fill="#fff2b9"/>"""
	return ""

static func paper(key:String)->StandardMaterial3D:
	if papers.has(key):return papers[key]
	var wide:=key in ["night","station"]
	var rect:="340 200" if wide else "200 240"
	var source:='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %s" width="%d" height="%d">%s</svg>'%[rect,408 if wide else 240,240 if wide else 288,art(key)]
	var image:=Image.new()
	if image.load_svg_from_string(source)!=OK:return null
	image.generate_mipmaps()
	var mat:=StandardMaterial3D.new()
	mat.albedo_texture=ImageTexture.create_from_image(image)
	mat.roughness=.96
	papers[key]=mat
	return mat

"""Index the offline player screenshots and audit their coverage."""
from pathlib import Path
import json
root = Path(__file__).resolve().parents[2] / "previews/world"
geo = json.loads((root/"blocks.json").read_text())
names = {
    "memorial": ("Memorial Hall", "Orchestra", "Stand between the curtains and look back up the aisle. Both wings lead to a balcony."),
    "library": ("Leatherby Libraries", "Rotunda", "Look for the old card index and the green reading lamps. Special Collections is upstairs."),
    "grand": ("Chapman Grand", "Expired kitchen", "Follow the stains to Jackson’s Shithole. Past the kitchen are two very different bedrooms and a neglected bathroom."),
    "court": ("Chapman Court", "Potters room", "Start with tea. Follow the kilns, the playbills and the recital room up to the orange trees."),
    "bibber": ("Bibber", "reading", "A wreath on the door, a book nook and a seed archive. The orchard theme continues into the yard."),
    "garage": ("Bibber railway workshop", "railway", "In the detached garage a miniature train passes the same groves as the line on the western edge of town."),
    "villa": ("Villa", "sale", "A pottery sale sets up outside. Inside, follow a piece from the sketches and glaze tests to the kiln."),
    "cambridge": ("Cambridge", "radio", "The ping-pong final has ended. The decks and mixer are still lit, and there’s a pile of unfinished revision."),
    "hell": ("Hell House", "hearth", "Look beyond the pink garage for an ember grate, a rehearsal setup and a suspiciously fresh pie."),
    "dodge": ("Dodge College", "lobby", "Walk through the marquee to a screening, then look for the flying saucer, Foley room and marked-up screenplay."),
    "market": ("Citrus Liquor & Market", "storefront", "Look behind the coolers for a delivery, the returns counter and stock waiting for the shelves."),
    "depot": ("Orange depot café", "coffee", "Find the jukebox in the booking hall and the forgotten luggage, then step out onto the rail platform."),
    "soda": ("Citrus Soda Fountain", "Cherry booths", "The old pharmacy now serves shakes. A row of bottles and the lettering by the pantry give away its history."),
    "antiques": ("Orchard Antique Mall", "Vintage den", "Look behind the clocks for a repair bench, then browse the framed prints and record bins."),
    "park": ("Recreation park", "basket", "Past the basketball court, look for wheel tracks, practice equipment, bleachers and a skate plaza."),
    "boulevard": ("Orange streets & Plaza", "Fountain", "Follow the palms past the studios, then head south for the fountain. These views include the curbside cars and the western rail line.")
}
geo["boulevard"]={"x":0,"z":169,"doors":0,"stairs":0,"views":[]}
for site in sorted(geo):
    if site.startswith("home"):
        v=geo[site]
        label=v["views"][-1]
        names[site]=(f"{308+int(site[4:])*7} · {label}", "parlor", f"Find the {label.lower()}’s print in the parlor and the studio in the garage. Continue past the kitchen to the back garden.")
photos=root/"walks/final"
allfiles=set()
for site,(title,hero,note) in names.items():
    info=geo[site]
    info.update(name=title, note=note)
    views=info["views"]
    files=sorted(p.stem.split("-",1)[1] for p in photos.glob(site+"-*.jpg"))
    assert set(views)<=set(files), (site,set(views)-set(files))
    assert hero in files,(site,hero)
    ordered=list(dict.fromkeys([hero]+views+files))
    info["views"]=ordered
    if site.startswith("home"):
        for tag in ("porch0","parlor","bedroom","bath","kitchen"):
            assert tag in files and (root/"walks/bungalow-first"/f"{site}-{tag}.jpg").is_file()
    info['x']=round(info['x'],2)
    info['z']=round(info['z'],2)
    allfiles.update(site+"-"+f for f in ordered)
assert allfiles==set(p.stem for p in photos.glob("*.jpg"))
assert set(names)==set(geo)
pairs=[p.stem for p in sorted((root/"before").glob("*.jpg")) if (root/"after"/p.name).exists()]
assert len(pairs)==28
legs=json.loads((root/"circuit.json").read_text())
assert len(legs)==len(names) and set(names)=={leg['from'] for leg in legs}
for i,leg in enumerate(legs):
    assert legs[i-1]['to']==leg['from'] and leg["path"] and leg["meters"]>0
for n,site in enumerate(names,1):
    arrival=f"arrivals/{n:02d}-{site}.jpg"
    assert (root/arrival).is_file()
    geo[site]["arrival"]=arrival
    geo[site]["code"]=n if n<=16 else 308+int(site[4:])*7
data={"stops":{k:geo[k] for k in names},"pairs":pairs,"legs":legs}
(root/"index-data.js").write_text("const guide="+json.dumps(data,ensure_ascii=False,separators=(',',':'))+";\n")
print('Photos',len(allfiles),'sites',len(geo),'paired views',len(pairs))

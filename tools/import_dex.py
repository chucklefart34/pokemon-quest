"""Build offline species data from PokeAPI's public CSV dataset."""
import csv, io, json, pathlib, urllib.request
BASE = "https://raw.githubusercontent.com/PokeAPI/pokeapi/master/data/v2/csv/"
def rows(name):
    with urllib.request.urlopen(BASE + name + ".csv", timeout=60) as response:
        return list(csv.DictReader(io.StringIO(response.read().decode("utf-8"))))
def main():
    species = {int(r["id"]):r for r in rows("pokemon_species") if 1 <= int(r["id"]) <= 1025}
    names = {int(r["pokemon_species_id"]):r["name"] for r in rows("pokemon_species_names") if r["local_language_id"] == "9"}
    defaults = {int(r["species_id"]):r for r in rows("pokemon") if r["is_default"] == "1"}
    stats = {}
    for r in rows("pokemon_stats"):
        stats.setdefault(int(r["pokemon_id"]), {})[int(r["stat_id"])] = int(r["base_stat"])
    types = {}
    for r in rows("pokemon_types"):
        types.setdefault(int(r["pokemon_id"]), []).append(int(r["type_id"]))
    type_names = {int(r["id"]):r["identifier"] for r in rows("types")}
    result = []
    for i in range(1,1026):
        s = species[i]
        p = int(defaults[i]["id"])
        height_dm = int(defaults[i]["height"])
        assert height_dm > 0
        st = stats[p]
        result.append(dict(id=i,name=names[i],height_dm=height_dm,generation=int(s["generation_id"]),
            legendary=s["is_legendary"]=="1",mythical=s["is_mythical"]=="1",
            evolves_from=int(s["evolves_from_species_id"] or 0),
            hp=st[1],attack=st[2],defense=st[3],special_attack=st[4],
            special_defense=st[5],speed=st[6],types=[type_names[t] for t in types[p]]))
    assert len(result)==1025 and result[844]["name"]=="Cramorant"
    out = pathlib.Path(__file__).resolve().parents[1]/"data"/"dex.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding="utf-8")
if __name__=="__main__":
    main()
    from render_audio import render
    render()

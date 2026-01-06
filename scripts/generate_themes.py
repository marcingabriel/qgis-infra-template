# import os
# import json

# PROJECTS_DIR = "../qgis-projects/prod"
# OUTPUT_FILE = "../qwc2-config/themesConfig.json"
# BASE_WMS_URL = "https://mapas.difft.com.br/"

# themes = []

# for file in sorted(os.listdir(PROJECTS_DIR)):
#     if file.endswith(".qgz") or file.endswith(".qgs"):
#         name = os.path.splitext(file)[0]

#         themes.append({
#             "title": name.replace("_", " ").title(),
#             "name": name,
#             "mapCrs": "EPSG:3857",
#             "thumbnail": f"assets/thumbnails/{name}.png",
#             "url": f"{BASE_WMS_URL}?map=/io/data/prod/{file}"
#         })

# config = {
#     "themes": themes,
#     "defaultTheme": themes[0]["name"] if themes else None
# }

# with open(OUTPUT_FILE, "w", encoding="utf-8") as f:
#     json.dump(config, f, indent=2, ensure_ascii=False)

# print(f"✔ themesConfig.json gerado com {len(themes)} projeto(s)")

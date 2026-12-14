import json
import pathlib
import sys

# Extract script parameters.
in_dir = sys.argv[1]
out_dir = pathlib.Path(sys.argv[2])

# Ensure that the output directory exists.
out_dir.mkdir(parents=True, exist_ok=True)

delimiter = "\n"

# Extract id and contents.
with open(in_dir) as source, open(out_dir / "documents.jsonl", "w") as target:
    for line in source:
        data = json.loads(line)
        target.write(json.dumps({
            "id": str(data["id"]),
            # Assumption is that the title and section also belong to the contents for pyserini.
            "contents": f'{data["title"]}{delimiter}{data["section"]}{delimiter}{data["contents"]}',

            # Unused properties I think?
            "title": data["title"],
            "section": data["section"]
        }) + delimiter)
import io
import os
import subprocess
import sys
import tarfile

renames = dict(arg.split("=", 1) for arg in sys.argv[1:])

with (
    tarfile.open(fileobj=sys.stdin.buffer, mode="r|gz") as source,
    tarfile.open(fileobj=sys.stdout.buffer, mode="w|gz") as target,
):
    for entry in source:
        parts = entry.name.split("/")
        if len(parts) < 4 or parts[1] != "skills" or parts[3] in renames.values():
            continue

        skill = parts[3]
        parts[3] = renames.get(skill, skill)
        entry.name = "/".join(parts)
        if not entry.isfile():
            target.addfile(entry)
            continue

        data = source.extractfile(entry).read()
        if parts[4:] == ["SKILL.md"] and skill in renames:
            data = subprocess.check_output(
                [
                    "yq",
                    "--exit-status",
                    "--front-matter=process",
                    "select(.name == strenv(OLD_NAME)) | .name = strenv(NEW_NAME)",
                    "-",
                ],
                input=data,
                env={**os.environ, "OLD_NAME": skill, "NEW_NAME": parts[3]},
            )

        if entry.name.endswith((".md", ".sh")):
            for original, renamed in renames.items():
                data = data.replace(
                    f'Skill tool with "{original}"'.encode(),
                    f'Skill tool with "{renamed}"'.encode(),
                )
                data = data.replace(
                    f"/{original} skill".encode(), f"/{renamed} skill".encode()
                )

        entry.size = len(data)
        target.addfile(entry, io.BytesIO(data))

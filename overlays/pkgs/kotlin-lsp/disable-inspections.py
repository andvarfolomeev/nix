# Flip enabledByDefault="true" to "false" for the given inspections in one XML
# entry of a jar. Rewrites the jar with zipfile: IntelliJ's ImmutableZipFile
# cannot read jars updated in place by Info-ZIP `zip`.
import os
import re
import sys
import zipfile

jar, entry, *names = sys.argv[1:]
tmp = jar + ".tmp"

with zipfile.ZipFile(jar) as zin, zipfile.ZipFile(tmp, "w") as zout:
    for info in zin.infolist():
        data = zin.read(info.filename)
        if info.filename == entry:
            for name in names:
                pattern = re.compile(
                    rb'(<localInspection\b[^>]*?shortName="'
                    + re.escape(name.encode())
                    + rb'"[^>]*?enabledByDefault=")true"',
                    re.S,
                )
                data, n = pattern.subn(rb'\1false"', data)
                if n != 1:
                    sys.exit(f"kotlin-lsp: inspection {name} not found in {entry}")
        zout.writestr(info, data)

os.replace(tmp, jar)

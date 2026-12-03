"""Package two already-rendered lower-cap ASCII STLs as a multipart 3MF."""

import collections
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
import zipfile

work_dir = Path(sys.argv[1])
target = Path(sys.argv[2])
root = ET.Element("model", {"unit": "millimeter", "xml:lang": "en-US", "xmlns": "http://schemas.microsoft.com/3dmanufacturing/core/2015/02"})
resources = ET.SubElement(root, "resources")
for object_id, name in enumerate(("body", "seal"), start=1):
    vertices, indices, faces, triangle = [], {}, [], []
    for line in (work_dir / f"{name}.stl").read_text().splitlines():
        parts = line.split()
        if parts and parts[0] == "vertex":
            vertex = tuple(float(value) for value in parts[1:4])
            if vertex not in indices:
                indices[vertex] = len(vertices)
                vertices.append(vertex)
            triangle.append(indices[vertex])
            if len(triangle) == 3:
                faces.append(tuple(triangle))
                triangle = []
    edges = collections.Counter(tuple(sorted((face[i], face[(i + 1) % 3]))) for face in faces for i in range(3))
    if not faces or triangle or any(n != 2 for n in edges.values()):
        raise ValueError(f"Invalid or non-manifold mesh: {name}")
    obj = ET.SubElement(resources, "object", {"id": str(object_id), "type": "model", "name": name})
    mesh = ET.SubElement(obj, "mesh")
    vs = ET.SubElement(mesh, "vertices")
    for x, y, z in vertices:
        ET.SubElement(vs, "vertex", {"x": str(x), "y": str(y), "z": str(z)})
    ts = ET.SubElement(mesh, "triangles")
    for a, b, c in faces:
        ET.SubElement(ts, "triangle", {"v1": str(a), "v2": str(b), "v3": str(c)})
    print(f"{name}: {len(vertices)} vertices, {len(faces)} triangles; closed edges")
assembly = ET.SubElement(resources, "object", {"id": "3", "type": "model", "name": "Lower cap fit test"})
components = ET.SubElement(assembly, "components")
for object_id in (1, 2):
    ET.SubElement(components, "component", {"objectid": str(object_id)})
ET.SubElement(ET.SubElement(root, "build"), "item", {"objectid": "3"})
with zipfile.ZipFile(target, "w", compression=zipfile.ZIP_DEFLATED) as archive:
    archive.writestr("[Content_Types].xml", '<?xml version="1.0"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/></Types>')
    archive.writestr("_rels/.rels", '<?xml version="1.0"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/></Relationships>')
    archive.writestr("3D/3dmodel.model", ET.tostring(root, encoding="utf-8", xml_declaration=True))
with zipfile.ZipFile(target) as archive:
    assert archive.testzip() is None
    ET.fromstring(archive.read("3D/3dmodel.model"))
print(f"Created {target}")

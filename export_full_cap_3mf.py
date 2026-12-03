"""Package the full cap's separate OpenSCAD STL exports as one multipart 3MF."""

import collections
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
import zipfile


PARTS = ("body", "seal_upper", "seal_lower")


def read_ascii_stl(path: Path):
    vertices = []
    indices = {}
    faces = []
    triangle = []

    for line in path.read_text(encoding="utf-8").splitlines():
        fields = line.split()
        if fields and fields[0] == "vertex":
            vertex = tuple(float(value) for value in fields[1:4])
            if vertex not in indices:
                indices[vertex] = len(vertices)
                vertices.append(vertex)
            triangle.append(indices[vertex])
            if len(triangle) == 3:
                faces.append(tuple(triangle))
                triangle = []

    edges = collections.Counter(
        tuple(sorted((face[index], face[(index + 1) % 3])))
        for face in faces
        for index in range(3)
    )
    if not faces or triangle or any(count != 2 for count in edges.values()):
        raise ValueError(f"Invalid or non-manifold mesh: {path.name}")
    return vertices, faces


def main(work_dir: Path, target: Path) -> None:
    namespace = "http://schemas.microsoft.com/3dmanufacturing/core/2015/02"
    root = ET.Element(
        "model",
        {
            "unit": "millimeter",
            "xml:lang": "en-US",
            "xmlns": namespace,
        },
    )
    resources = ET.SubElement(root, "resources")

    for object_id, name in enumerate(PARTS, start=1):
        vertices, faces = read_ascii_stl(work_dir / f"{name}.stl")
        obj = ET.SubElement(
            resources,
            "object",
            {"id": str(object_id), "type": "model", "name": name},
        )
        mesh = ET.SubElement(obj, "mesh")
        vertex_list = ET.SubElement(mesh, "vertices")
        for x, y, z in vertices:
            ET.SubElement(
                vertex_list,
                "vertex",
                {"x": str(x), "y": str(y), "z": str(z)},
            )
        triangles = ET.SubElement(mesh, "triangles")
        for first, second, third in faces:
            ET.SubElement(
                triangles,
                "triangle",
                {"v1": str(first), "v2": str(second), "v3": str(third)},
            )
        print(f"{name}: {len(vertices)} vertices, {len(faces)} triangles; closed mesh")

    assembly_id = len(PARTS) + 1
    assembly = ET.SubElement(
        resources,
        "object",
        {"id": str(assembly_id), "type": "model", "name": "Smoker pipe cap"},
    )
    components = ET.SubElement(assembly, "components")
    for object_id in range(1, assembly_id):
        ET.SubElement(components, "component", {"objectid": str(object_id)})

    build = ET.SubElement(root, "build")
    ET.SubElement(build, "item", {"objectid": str(assembly_id)})

    target.parent.mkdir(parents=True, exist_ok=True)
    content_types = (
        '<?xml version="1.0"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>'
        "</Types>"
    )
    relationships = (
        '<?xml version="1.0"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Target="/3D/3dmodel.model" Id="rel0" '
        'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>'
        "</Relationships>"
    )
    with zipfile.ZipFile(target, "w", compression=zipfile.ZIP_DEFLATED) as archive:
        archive.writestr("[Content_Types].xml", content_types)
        archive.writestr("_rels/.rels", relationships)
        archive.writestr(
            "3D/3dmodel.model",
            ET.tostring(root, encoding="utf-8", xml_declaration=True),
        )
    with zipfile.ZipFile(target) as archive:
        if archive.testzip() is not None:
            raise ValueError(f"Corrupt 3MF archive: {target}")
        ET.fromstring(archive.read("3D/3dmodel.model"))
    print(f"Created {target}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("Usage: export_full_cap_3mf.py WORK_DIR TARGET_3MF")
    main(Path(sys.argv[1]), Path(sys.argv[2]))

#!/usr/bin/env python3
"""
Convert separate STL files into a multi-color 3MF file
"""
import struct
import zipfile
import os
from xml.etree.ElementTree import Element, SubElement, tostring
from xml.dom import minidom

def read_stl_ascii(filename):
    """Read an ASCII STL file and return vertices and triangles"""
    triangles = []
    with open(filename, 'r') as f:
        current_tri = []
        for line in f:
            line = line.strip()
            if line.startswith('vertex'):
                parts = line.split()
                vertex = (float(parts[1]), float(parts[2]), float(parts[3]))
                current_tri.append(vertex)
                if len(current_tri) == 3:
                    triangles.append(current_tri)
                    current_tri = []
    return triangles

def read_stl_binary(filename):
    """Read a binary STL file and return vertices and triangles"""
    with open(filename, 'rb') as f:
        # Skip header (80 bytes)
        f.read(80)
        # Read number of triangles
        num_triangles_data = f.read(4)
        if len(num_triangles_data) < 4:
            # Not enough data, probably ASCII
            return None
        num_triangles = struct.unpack('<I', num_triangles_data)[0]

        triangles = []
        for _ in range(num_triangles):
            # Skip normal (12 bytes)
            normal_data = f.read(12)
            if len(normal_data) < 12:
                return None
            # Read 3 vertices (3 * 12 bytes)
            v1_data = f.read(12)
            v2_data = f.read(12)
            v3_data = f.read(12)
            if len(v1_data) < 12 or len(v2_data) < 12 or len(v3_data) < 12:
                return None
            v1 = struct.unpack('<fff', v1_data)
            v2 = struct.unpack('<fff', v2_data)
            v3 = struct.unpack('<fff', v3_data)
            # Skip attribute byte count (2 bytes)
            f.read(2)

            triangles.append([v1, v2, v3])

    return triangles

def read_stl(filename):
    """Read an STL file (auto-detect binary or ASCII)"""
    # Try binary first
    triangles = read_stl_binary(filename)
    if triangles is None:
        # Fall back to ASCII
        triangles = read_stl_ascii(filename)
    return triangles

def create_3mf_model(parts_data):
    """Create 3MF model XML with multiple parts"""
    # Create root element with proper namespaces
    model = Element('model', {
        'unit': 'millimeter',
        'xml:lang': 'en-US',
        'xmlns': 'http://schemas.microsoft.com/3dmanufacturing/core/2015/02',
        'xmlns:m': 'http://schemas.microsoft.com/3dmanufacturing/material/2015/02'
    })

    # Add metadata
    metadata = SubElement(model, 'metadata', {'name': 'Application'})
    metadata.text = 'Multi-color Tile Generator'

    # Create resources
    resources = SubElement(model, 'resources')

    # Add materials with proper color definitions
    basematerials = SubElement(resources, 'basematerials', {'id': '1'})
    SubElement(basematerials, 'base', {
        'name': 'Grey PLA',
        'displaycolor': '#808080'
    })
    SubElement(basematerials, 'base', {
        'name': 'White PLA',
        'displaycolor': '#FFFFFF'
    })
    SubElement(basematerials, 'base', {
        'name': 'Green PLA',
        'displaycolor': '#008000'
    })

    # Add each part as an object
    object_id = 2
    for part_name, triangles, material_idx in parts_data:
        obj = SubElement(resources, 'object', {
            'id': str(object_id),
            'type': 'model',
            'pid': '1',
            'pindex': str(material_idx)
        })

        mesh = SubElement(obj, 'mesh')
        vertices_elem = SubElement(mesh, 'vertices')
        triangles_elem = SubElement(mesh, 'triangles')

        # Collect unique vertices
        vertex_map = {}
        vertex_list = []

        for tri in triangles:
            for vertex in tri:
                v_key = vertex
                if v_key not in vertex_map:
                    vertex_map[v_key] = len(vertex_list)
                    vertex_list.append(vertex)

        # Add vertices
        for v in vertex_list:
            SubElement(vertices_elem, 'vertex', {
                'x': f'{v[0]:.6f}',
                'y': f'{v[1]:.6f}',
                'z': f'{v[2]:.6f}'
            })

        # Add triangles
        for tri in triangles:
            v1_idx = vertex_map[tri[0]]
            v2_idx = vertex_map[tri[1]]
            v3_idx = vertex_map[tri[2]]
            SubElement(triangles_elem, 'triangle', {
                'v1': str(v1_idx),
                'v2': str(v2_idx),
                'v3': str(v3_idx)
            })

        object_id += 1

    # Create build section
    build = SubElement(model, 'build')
    # Add all objects to build (stacked on top of each other)
    for i in range(len(parts_data)):
        SubElement(build, 'item', {
            'objectid': str(i + 2),
            'transform': '1 0 0 0 1 0 0 0 1 0 0 0'
        })

    # Pretty print XML
    rough_string = tostring(model, 'utf-8')
    reparsed = minidom.parseString(rough_string)
    return reparsed.toprettyxml(indent='  ', encoding='UTF-8')

def create_multicolor_3mf(output_file, parts):
    """
    Create a multi-color 3MF file from STL parts
    parts: list of tuples (stl_filename, part_name, material_index)
    """
    # Read all STL files
    parts_data = []
    for stl_file, part_name, material_idx in parts:
        print(f"Reading {stl_file}...")
        triangles = read_stl(stl_file)
        parts_data.append((part_name, triangles, material_idx))

    # Create 3MF model XML
    model_xml = create_3mf_model(parts_data)

    # Create 3MF package (ZIP file)
    with zipfile.ZipFile(output_file, 'w', zipfile.ZIP_DEFLATED) as zf:
        # Add [Content_Types].xml
        content_types = '''<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
</Types>'''
        zf.writestr('[Content_Types].xml', content_types)

        # Add _rels/.rels
        rels = '''<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>'''
        zf.writestr('_rels/.rels', rels)

        # Add 3D model
        zf.writestr('3D/3dmodel.model', model_xml)

    print(f"Created {output_file}")

if __name__ == '__main__':
    # Define the parts: (stl_file, part_name, material_index)
    # material_index: 0=base grey, 1=white, 2=green
    parts = [
        ('tile-base.stl', 'Base Tile', 0),
        ('tile-green-layer.stl', 'Green Tree', 2)
    ]

    create_multicolor_3mf('tile-3x3-tree-multicolor.3mf', parts)
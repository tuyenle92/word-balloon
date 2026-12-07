using UnityEngine;
using UnityEngine.Splines;
using Unity.Mathematics;
using System;

[RequireComponent(typeof(MeshFilter))]
[RequireComponent(typeof(MeshRenderer))]
[RequireComponent(typeof(SplineContainer))]
class BirdBody: MonoBehaviour
{
    private MeshFilter meshFilter;
    private SplineContainer splineContainer;
    private int segments = 64;

    void Start()
    {
        meshFilter = GetComponent<MeshFilter>();
        splineContainer = GetComponent<SplineContainer>();
        GenerateMesh();
    }

    private void GenerateMesh()
    {   
        Mesh mesh = new Mesh();

        Spline spline = splineContainer.Spline;
        Vector3[] vertices = new Vector3[segments];
        

        for (int i = 0; i < segments; i++)
        {
            float t = (float) i / segments;
            spline.Evaluate(t, out float3 position, out float3 tangent, out float3 upVector);
            
            vertices[i] = position;
        }

        mesh.vertices = vertices;
        mesh.triangles = EarClipping.Triangulate(vertices);

        mesh.RecalculateBounds();

        mesh.uv = GenerateUV(vertices, mesh.bounds);
        
        mesh.RecalculateNormals();

        meshFilter.sharedMesh = mesh;

        SetShaderBoundary(vertices);
    }

    private Vector2[] GenerateUV(Vector3[] vertices, Bounds bounds)
    {
        Vector2[] uv = new Vector2[vertices.Length];


        for (int i = 0; i < uv.Length; i++)
        {
            float x = Mathf.InverseLerp(bounds.min.x, bounds.max.x, vertices[i].x);
            float y = Mathf.InverseLerp(bounds.min.y, bounds.min.y, vertices[i].y);
            uv[i] = new Vector2(x, y);
        }

        return uv;
    }

    private void SetShaderBoundary(Vector3[] vertices)
    {
        Vector4[] points = new Vector4[256];

        for (int i = 0; i < vertices.Length; i++)
        {
            points[i] = new Vector4(
                vertices[i].x,
                vertices[i].y,
                0f,
                0f
            );
        }

        Material material = GetComponent<MeshRenderer>().material;

        material.SetInt("_BoundaryCount", vertices.Length);
        material.SetVectorArray("_Boundary", points);
    }
}
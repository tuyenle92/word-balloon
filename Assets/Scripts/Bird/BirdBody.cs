using UnityEngine;
using UnityEngine.Splines;

[RequireComponent(typeof(MeshFilter))]
[RequireComponent(typeof(MeshRenderer))]
class BirdBody: MonoBehaviour
{
    private Mesh mesh;
    private SplineContainer splineContainer;

    void Start()
    {
        mesh = GetComponent<Mesh>();
        splineContainer = GetComponent<SplineContainer>();
    }
}
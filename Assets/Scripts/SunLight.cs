using UnityEngine;

[ExecuteAlways]
public class SunLight : MonoBehaviour
{
    [SerializeField]
    private Color lightColor = Color.white;

    [SerializeField, Range(0f, 2f)]
    private float intensity = 1f;

    [SerializeField]
    private Color ambientColor = new Color(0.86f, 0.93f, 1f);

    [SerializeField, Range(0f, 1f)]
    private float ambientStrength = 0.3f;

    [SerializeField]
    private Camera targetCamera;

    [SerializeField, Range(0f, 2f)]
    private float lightDepth = 1f;

    private MeshRenderer meshRenderer;

    void Start()
    {
        meshRenderer = GetComponent<MeshRenderer>();
        meshRenderer.sortingOrder = 7;
    }

    void Update()
    {
        Shader.SetGlobalVector(
            "_EnvironmentLightDirection",
            GetLightDirection()
        );

        Shader.SetGlobalColor(
            "_EnvironmentLightColor",
            lightColor
        );

        Shader.SetGlobalFloat(
            "_EnvironmentLightIntensity",
            intensity
        );

        Shader.SetGlobalColor(
            "_EnvironmentAmbientColor",
            ambientColor
        );

        Shader.SetGlobalFloat(
            "_EnvironmentAmbientStrength",
            ambientStrength
        );
    }

    private Vector3 GetLightDirection()
    {
        Vector3 sunPosition =
            targetCamera.WorldToViewportPoint(transform.position);

        float x = (sunPosition.x - 0.5f) * 2f;
        float y = (sunPosition.y - 0.5f) * 2f;

        x *= targetCamera.aspect;

        return new Vector3(x, y, lightDepth).normalized;
    }
}
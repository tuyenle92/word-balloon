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


    [Header("Day Sky")]
    [SerializeField]
    private Color dayZenithColor = new Color(0.157f, 0.475f, 0.773f);

    [SerializeField]
    private Color dayHorizonColor = new Color(0.863f, 0.933f, 0.969f);

    [Header("Night Sky")]
    [SerializeField] 
    private Color nightZenithColor = new Color(0.02f, 0.02f, 0.05f);

    [SerializeField]
    private Color nightHorizonColor = new Color(0.02f, 0.02f, 0.05f);

    [Header("Atmosphere")]
    [SerializeField, Range(0, 1)]
    private float daylight = 1f;

    [SerializeField, Range(0.1f, 5f)]
    private float gradientPower = 0.65f;

    [SerializeField]
    private Color hazeColor = new Color(0.96f, 0.97f, 0.98f);

    [SerializeField, Range(0, 1)]
    private float hazeStrength = 0.6f;

    [SerializeField]
    private float hazeFalloff = 5f;

    [SerializeField]
    private Camera targetCamera;

    [SerializeField, Range(0f, 2f)]
    private float lightDepth = 1f;

    void Update()
    {
        UpdateEnvironment();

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

    private void UpdateEnvironment()
    {
        Color zenithColor = Color.Lerp(
            nightZenithColor,
            dayZenithColor,
            daylight
        );

        Color horizonColor = Color.Lerp(
            nightHorizonColor,
            dayHorizonColor,
            daylight
        );

        Shader.SetGlobalColor(
            "_EnvironmentZenithColor", zenithColor);

        Shader.SetGlobalColor(
            "_EnvironmentHorizonColor", horizonColor);

        Shader.SetGlobalFloat(
            "_EnvironmentGradientPower", gradientPower);

        Shader.SetGlobalColor(
            "_EnvironmentHazeColor", hazeColor);

        Shader.SetGlobalFloat(
            "_EnvironmentHazeStrength", hazeStrength * daylight);

        Shader.SetGlobalFloat(
            "_EnvironmentHazeFalloff", hazeFalloff);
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
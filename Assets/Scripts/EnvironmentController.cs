using UnityEngine;

public class EnvironmentController : MonoBehaviour
{
    [Header("Sun Lighting")]
    [SerializeField]
    private Color sunLightColor = new Color(1f, 0.98f, 0.922f);

    [SerializeField, Range(0f, 2f)]
    private float sunIntensity = 1f;

    [SerializeField]
    private Color dayAmbientColor = new Color(0.86f, 0.93f, 1f);

    [SerializeField, Range(0f, 1f)]
    private float dayAmbientStrength = 0.3f;


    [Header("Moon Lighting")]
    [SerializeField]
    private Color moonLightColor = new Color(0.71f, 0.8f, 1f);

    [SerializeField, Range(0f, 2f)]
    private float moonIntensity = 0.15f;

    [SerializeField]
    private Color nightAmbientColor = new Color(0.4f, 0.5f, 0.7f);

    [SerializeField, Range(0f, 1f)]
    private float nightAmbientStrength = 0.1f;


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

    [Header("Celestial Bodies")]
    [SerializeField]
    private GameObject sun;

    [SerializeField]
    private GameObject moon;

    void Update()
    {
        UpdateEnvironment();
        UpdateLighting();
    }

    private void UpdateLighting()
    {
        float sunWeight = daylight;
        float moonWeight = 1f - daylight;

        // Update Sun lighting
        Shader.SetGlobalVector(
            "_SunLightDirection",
            GetLightDirection(sun.transform)
        );

        Shader.SetGlobalColor(
            "_SunLightColor",
            sunLightColor
        );

        Shader.SetGlobalFloat(
            "_SunLightIntensity",
            sunIntensity * sunWeight
        );


        // Update Moon lighting
        Shader.SetGlobalVector(
            "_MoonLightDirection",
            GetLightDirection(moon.transform)
        );

        Shader.SetGlobalColor(
            "_MoonLightColor",
            moonLightColor
        );

        Shader.SetGlobalFloat(
            "_MoonLightIntensity",
            moonIntensity * moonWeight
        );

        // Update Ambient lighting
        Shader.SetGlobalColor(
            "_EnvironmentAmbientColor",
            Color.Lerp(nightAmbientColor, dayAmbientColor, daylight)
        );

        Shader.SetGlobalFloat(
            "_EnvironmentAmbientStrength",
            Mathf.Lerp(nightAmbientStrength, dayAmbientStrength, daylight)
        );

        Shader.SetGlobalFloat(
            "_EnvironmentDaylight",
            daylight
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

    private Vector3 GetLightDirection(Transform source)
    {
        Vector3 position =
            targetCamera.WorldToViewportPoint(source.position);

        float x = (position.x - 0.5f) * 2f;
        float y = (position.y - 0.5f) * 2f;

        x *= targetCamera.aspect;

        return new Vector3(x, y, lightDepth).normalized;
    }

}

#ifndef CUSTOM_LIGHTING_INCLUDED
#define CUSTOM_LIGHTING_INCLUDED
#include "Environment.hlsl"

// Global environmental lighting properties
float4 _EnvironmentLightDirection;
float4 _EnvironmentLightColor;
float4 _EnvironmentAmbientColor;

float _EnvironmentLightIntensity;
float _EnvironmentAmbientStrength;

// Lambert diffuse
float LambertDiffuse(float3 normal, float3 lightDir)
{
    return saturate(dot(normal, lightDir));
}

// Blinn-Phong specular
float BlinnPhongSpecular(
    float3 normal,
    float3 lightDir,
    float3 viewDir,
    float shininess,
    float specularStrength)
{
    float3 halfDir = normalize(lightDir + viewDir);

    float specular = pow(
        saturate(dot(normal, halfDir)),
        shininess
    );

    return specular * specularStrength;
}

float Fresnel(
    float3 normal,
    float3 viewDir,
    float f0)
{
    float cosTheta = saturate(dot(normal, viewDir));

    return f0 + (1.0 - f0)
        * pow(1.0 - cosTheta, 5.0);
}

// Combined environmental lighting
float3 ApplyEnvironmentLighting(
    float3 baseColor,
    float3 normal,
    float3 viewDir,
    float shininess,
    float specularStrength,
    float reflectionStrength)
{
    float3 lightDir =
        normalize(_EnvironmentLightDirection.xyz);

    float diffuse = LambertDiffuse(normal, lightDir);

    float specular = BlinnPhongSpecular(
        normal,
        lightDir,
        viewDir,
        shininess,
        specularStrength
    );

    specular *= step(0.0001, diffuse);

    float3 light = _EnvironmentLightColor.rgb
                 * _EnvironmentLightIntensity;

    float3 ambient = _EnvironmentAmbientColor.rgb
                   * _EnvironmentAmbientStrength;

    float3 finalColor =
        baseColor * (ambient + diffuse * light)
        + specular * light;

    // Environment reflection
    float3 reflectionDir = reflect(-viewDir, normal);

    float3 reflectionColor = SampleEnvironment(reflectionDir);

    float fresnel = Fresnel(
        normal,
        viewDir,
        reflectionStrength
    );

    return lerp(
        finalColor,
        reflectionColor,
        fresnel
    );
}

#endif
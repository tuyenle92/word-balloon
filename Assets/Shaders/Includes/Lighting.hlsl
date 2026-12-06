#ifndef CUSTOM_LIGHTING_INCLUDED
#define CUSTOM_LIGHTING_INCLUDED
#include "Environment.hlsl"

// Global environmental lighting properties
float4 _SunLightDirection;
float4 _SunLightColor;
float _SunLightIntensity;

float4 _MoonLightDirection;
float4 _MoonLightColor;
float _MoonLightIntensity;

float4 _EnvironmentAmbientColor;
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

float3 CalculateDirectionalLighting(
    float3 baseColor,
    float3 normal,
    float3 viewDir,
    float3 lightDir,
    float3 lightColor,
    float intensity,
    float shininess,
    float specularStrength)
{
    lightDir = normalize(lightDir);

    float diffuse = LambertDiffuse(
        normal,
        lightDir
    );

    float specular = BlinnPhongSpecular(
        normal,
        lightDir,
        viewDir,
        shininess,
        specularStrength
    );

    specular *= step(0.0001, diffuse);

    float3 light = lightColor * intensity;

    return baseColor * diffuse * light
         + specular * light;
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
    // Direct sunlight
    float3 sunlight = CalculateDirectionalLighting(
        baseColor,
        normal,
        viewDir,
        _SunLightDirection.xyz,
        _SunLightColor.rgb,
        _SunLightIntensity,
        shininess,
        specularStrength
    );

    // Direct moonlight
    float3 moonlight = CalculateDirectionalLighting(
        baseColor,
        normal,
        viewDir,
        _MoonLightDirection.xyz,
        _MoonLightColor.rgb,
        _MoonLightIntensity,
        shininess,
        specularStrength
    );

    // Indirect ambient illumination
    float3 ambient =
        baseColor *
        _EnvironmentAmbientColor.rgb *
        _EnvironmentAmbientStrength;

    // Superposition of light contributions
    float3 finalColor =
        sunlight + moonlight + ambient;

    // Environment reflection
    float3 reflectionDir = reflect(-viewDir, normal);

    float3 reflectionColor =
        SampleEnvironment(reflectionDir);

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
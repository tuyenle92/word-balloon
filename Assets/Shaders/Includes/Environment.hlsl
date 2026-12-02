#ifndef CUSTOM_ENVIRONMENT_INCLUDED
#define CUSTOM_ENVIRONMENT_INCLUDED

float4 _EnvironmentZenithColor;
float4 _EnvironmentHorizonColor;
float4 _EnvironmentGroundColor;
float4 _EnvironmentHazeColor;

float _EnvironmentGradientPower;
float _EnvironmentHazeStrength;
float _EnvironmentHazeFalloff;

float3 SampleSky(float elevation)
{
    float y = saturate(elevation);

    // Sky gradient
    float t = pow(y, _EnvironmentGradientPower);

    float3 skyColor = lerp(
        _EnvironmentHorizonColor.rgb,
        _EnvironmentZenithColor.rgb,
        t
    );

    // Atmospheric haze
    float haze = exp(-y * _EnvironmentHazeFalloff);

    skyColor = lerp(
        skyColor,
        _EnvironmentHazeColor.rgb,
        haze * _EnvironmentHazeStrength
    );

    return skyColor;
}

float3 SampleEnvironment(float3 direction)
{
    if (direction.y >= 0.0)
    {
        return SampleSky(direction.y);
    }

    return lerp(
        SampleSky(0.0),
        _EnvironmentGroundColor.rgb,
        saturate(-direction.y)
    );
}

#endif
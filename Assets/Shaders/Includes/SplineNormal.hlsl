#ifndef SPLINE_NORMAL_INCLUDED
#define SPLINE_NORMAL_INCLUDED
#define MAX_BOUNDARY_POINTS 256

float4 _Boundary[MAX_BOUNDARY_POINTS];
int _BoundaryCount;

float2 ClosestPointOnSegment(float2 p, float2 a, float2 b)
{
    float2 ab = b - a;

    float t = saturate(
        dot(p - a, ab) /
        max(dot(ab, ab), 0.000001)
    );

    return a + t * ab;
}

float2 ClosestBoundaryPoint(float2 p)
{    
    float minDistanceSquared = 1e20;
    float2 closest = p;

    for (int i = 0; i < _BoundaryCount; i++)
    {
        int next = (i + 1) % _BoundaryCount;

        float2 a = _Boundary[i].xy;
        float2 b = _Boundary[(i + 1) % _BoundaryCount].xy;

        float2 q = ClosestPointOnSegment(p, a, b);

        float2 delta = p - q;
        float distanceSquared = dot(delta, delta);

        if (distanceSquared < minDistanceSquared)
        {
            minDistanceSquared = distanceSquared;
            closest = q;
        }
    }
    return closest;
}

float2 CalculateSmoothGradient(float2 p, float minDistance, float normalSharpness)
{
    float2 gradient = float2(0, 0);
    float totalWeight = 0.0;

    float epsilon = 0.05;

    for (int i = 0; i < _BoundaryCount; i++)
    {
        int next = (i + 1) % _BoundaryCount;

        float2 a = _Boundary[i].xy;
        float2 b = _Boundary[next].xy;

        float2 q = ClosestPointOnSegment(p, a, b);

        float2 delta = p - q;

        float d = length(delta);

        float2 direction = delta / sqrt(
            dot(delta, delta) + epsilon * epsilon
        );

        float weight = exp(
            -normalSharpness * (d - minDistance)
        );

        gradient += weight * direction;
        totalWeight += weight;
    }

    return gradient / max(totalWeight, 0.000001);
}

float3 CalculateSplineNormal(float2 p, float roundingRadius, float normalSharpness)
{
    float2 closest = ClosestBoundaryPoint(p);

    float d = length(p - closest);

    float2 gradient = CalculateSmoothGradient(p, d, normalSharpness);

    float k = 1.0 - saturate(
        d / max(roundingRadius, 0.000001)
    );

    float z = sqrt(saturate(1.0 - k * k));

    return normalize(float3(-gradient * k, max(z, 0.000001)));
}

#endif
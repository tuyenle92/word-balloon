Shader "Custom/Fuselage"
{
    Properties
    {
         _Color("Color", Color) = (1, 1, 1, 1)
        _Shininess("Shininess", Range(1, 128)) = 32
        _SpecularStrength("Specular Strength", Range(0, 1)) = 0.4
        _ReflectionStrength("Reflection Strength", Range(0, 1)) = 0.2
        _HalfLength("Body Half Length", Range(0, 1)) = 0.4
        _Radius("Body Radius", Range(0.01, 1)) = 0.3
        _NoseLength("Nose Length", Range(0.01, 1)) = 0.5
        _NosePower("Nose Curvature", Range(0.25, 2)) = 0.65
    }

    SubShader
    {
        Tags {
            "RenderType" = "Geometry"
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Opaque"
        }

        Pass
        {
            Cull Off
            ZWrite Off
            ZTest LEqual
            Blend SrcAlpha OneMinusSrcAlpha

            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Includes/Lighting.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float _Shininess;
                float _SpecularStrength;
                float _ReflectionStrength;
                float _HalfLength;
                float _Radius;
                float _NoseLength;
                float _NosePower;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float4 uv : TEXCOORD0;
                float4 color : COLOR;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
            };

            float FuselageRadius(float x)
            {
                // Rounded tail
                if (x < -_HalfLength)
                {
                    float t = (x + _HalfLength) / _Radius;

                    return _Radius *
                        sqrt(saturate(1.0 - t * t));
                }

                // Tapered nose
                if (x > _HalfLength)
                {
                    float t = saturate(
                        (x - _HalfLength) / _NoseLength
                    );

                    return _Radius *
                        pow(saturate(1.0 - t * t), _NosePower);
                }

                // Cylindrical body
                return _Radius;
            }

            Varyings vert(Attributes input)
            {
                Varyings output;

                output.positionCS =
                    TransformObjectToHClip(
                        input.positionOS.xyz
                    );

                output.uv = input.uv;
                output.color = input.color;

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                float2 p = input.uv * 2.0 - 1.0;

                float radius = FuselageRadius(p.x);

                // Clip the longitudinal boundaries
                clip(p.x + _HalfLength + _Radius);
                clip(_HalfLength + _NoseLength - p.x);

                // Clip the vertical boundaries
                float d = abs(p.y) - radius;

                clip(-d);


                float epsilon = 0.001;

                float drdx = (
                    FuselageRadius(p.x + epsilon) -
                    FuselageRadius(p.x - epsilon)
                ) / (2.0 * epsilon);

                float z = sqrt(
                    max(0.0, radius * radius - p.y * p.y)
                );

                float3 normalOS = normalize(
                    float3(-radius * drdx, p.y, z)
                );

                if (radius < 0.0001)
                {
                    normalOS = float3(
                        p.x > 0.0 ? 1.0 : -1.0,
                        0.0,
                        0.0
                    );
                }

                float3 normalWS = TransformObjectToWorldNormal(normalOS);

                float3 viewDir = float3(0, 0, 1);

                

                // Shared lighting
                float3 finalColor = ApplyEnvironmentLighting(
                    _Color.rgb,
                    normalWS,
                    viewDir,
                    _Shininess,
                    _SpecularStrength,
                    _ReflectionStrength
                );
                
                return half4(finalColor, _Color.a);
            }
            
            ENDHLSL
        }
    }
}
Shader "Custom/Capsule"
{
    Properties
    {
        _Color("Color", Color) = (1, 1, 1, 1)
        _HalfLength("Half Length", Range(0, 0.9)) = 0.5
        _Radius("Radius", Range(0.01, 0.9)) = 0.3
        _Shininess("Shininess", Range(1, 128)) = 32
        _SpecularStrength("Specular Strength", Range(0, 1)) = 0.4
        _ReflectionStrength("Reflection Strength", Range(0, 1)) = 0.2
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
                float _HalfLength;
                float _Radius;
                float _Shininess;
                float _SpecularStrength;
                float _ReflectionStrength;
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

            float Circle(float2 p, float2 c, float r)
            {
                return length(p - c) - r;
            }

            float Rectangle(float2 p, float2 halfSize)
            {
                float2 d = abs(p) - halfSize;

                return max(d.x, d.y);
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

                float w = _HalfLength;
                float r = _Radius;

                // Geometry
                float2 center = float2(clamp(p.x, -w, w), 0.0);

                float d = length(p - center) - r;

                clip(-d);

                // Surface normal
                float2 q = (p - center) / r;

                float z = sqrt(saturate(1.0 - dot(q, q)));

                float3 normal = normalize(float3(q, z));

                float3 viewDir = float3(0, 0, 1);

                // Shared lighting
                float3 finalColor = ApplyEnvironmentLighting(
                    _Color.rgb,
                    normal,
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

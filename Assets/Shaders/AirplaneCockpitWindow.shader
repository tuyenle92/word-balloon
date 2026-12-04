
Shader "Custom/AirplaneCockpitWindow"
{
    Properties
    {
        _BaseColor ("Base Color", Color) = (0.8, 0.02, 0.04, 1)
        _Shininess ("Shininess", Range(1, 128)) = 32
        _SpecularStrength ("Shine Strength", Range(0, 2)) = 0.8
        _ReflectionStrength("Reflection Strength", Range(0, 1)) = 0.2
    }

    SubShader
    {
        Tags
        {
            "Queue" = "Geometry"
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Opaque"
        }

        Pass
        {
            Cull Off
            ZWrite On
            ZTest LEqual
            Blend Off

            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Includes/Lighting.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float4 _BaseColor;
                float _Shininess;
                float _SpecularStrength;
                float _ReflectionStrength;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                output.positionCS =
                    TransformObjectToHClip(
                        input.positionOS.xyz
                    );

                output.uv = input.uv;

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                float2 p = input.uv;

                // Quarter circle silhouette
                float d = dot(p, p) - 1.0;

                clip(-d);

                // Virtual cylindrical surface
                float z = sqrt(saturate(1.0 - p.y * p.y));

                float3 normalOS = float3(0, p.y, z);
                float3 normalWS = TransformObjectToWorldNormal(normalOS);

                float3 viewDir = float3(0, 0, 1);

                float3 finalColor = ApplyEnvironmentLighting(
                    _BaseColor.rgb,
                    normalWS,
                    viewDir,
                    _Shininess,
                    _SpecularStrength,
                    _ReflectionStrength
                );

                return half4(finalColor, _BaseColor.a);
            }

            ENDHLSL
        }
    }
}

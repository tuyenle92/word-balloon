Shader "Custom/BirdFrontWing"
{
    Properties
    {
        _BaseColor ("Body Color", Color) = (0.8, 0.02, 0.04, 1)
        _RoundingRadius("Rounding Radius", Float) = 0.15
        _NormalSharpness("Normal Sharpness", Range(1, 20)) = 8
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
            #include "../Includes/Lighting.hlsl"
            #include "../Includes/SplineNormal.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float4 _BaseColor;
                float _RoundingRadius;
                float _NormalSharpness;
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
                float2 positionOS : TEXCOORD1;
            };


            
            Varyings vert(Attributes input)
            {
                Varyings output;

                output.positionCS =
                    TransformObjectToHClip(
                        input.positionOS.xyz
                    );

                output.uv = input.uv;
                output.positionOS = input.positionOS.xy;

                return output;
            }
            

            half4 frag(Varyings input) : SV_Target
            {
                float3 viewDir = float3(0, 0, 1);

                float3 normalOS = CalculateSplineNormal(
                    input.positionOS,
                    _RoundingRadius,
                    _NormalSharpness
                );

                float3 normal = TransformObjectToWorldNormal(
                    normalOS
                );

                float3 finalColor = ApplyEnvironmentLighting(
                    _BaseColor.rgb,
                    normal,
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

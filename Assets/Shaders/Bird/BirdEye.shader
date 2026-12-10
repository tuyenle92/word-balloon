Shader "Custom/BirdEye"
{
    Properties
    {
        _OuterColor ("Outer Color", Color) = (0.3419366, 0.5858154, 0.6415094, 1)
        _InnerColor ("Inner Color", Color) = (0, 0, 0, 1)
        _Radius ("Radius", Range(0, 1)) = 0.6
        _PupilRatio("Pupil Ratio", Range(0, 1)) = 0.65
        _Smoothness ("Edge Softness", Range(0.001, 0.1)) = 0.005
        _Shininess("Shininess", Range(1, 128)) = 32
        _SpecularStrength("Specular Strength", Range(0, 1)) = 0.4
        _ReflectionStrength("Reflection Strength", Range(0, 1)) = 0.2
    }

    SubShader
    {
        Tags
        {
            "Queue" = "Transparent"
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Transparent"
        }

        Pass
        {
            Cull Off
            ZWrite Off
            ZTest Always
            Blend SrcAlpha OneMinusSrcAlpha

            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "../Includes/Lighting.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float4 _OuterColor;
                float4 _InnerColor;
                float _Radius;
                float _PupilRatio;
                float _Smoothness;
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
                float2 p = input.uv * 2 - 1;
                float2 q = p / max(_Radius, 0.000001);
                float dist = length(q);

                float z = sqrt(
                    saturate(1.0 - dot(q, q))
                );
                float3 normal = TransformObjectToWorldNormal(normalize(float3(p, z)));

                float outerSDF = dist - _Radius;
                float innerSDF = dist - _Radius * 0.5 - _PupilRatio;
                
                float aa = fwidth(dist) + _Smoothness;

                float outerAlpha = 1.0 - smoothstep(-aa, aa, outerSDF);
                float innerAlpha = 1.0 - smoothstep(-aa, aa, innerSDF);

                float3 viewDir = float3(0, 0, 1);

                float3 baseColor = lerp(
                    _OuterColor.rgb,
                    _InnerColor.rgb,
                    innerAlpha
                );

                float3 finalColor = ApplyEnvironmentLighting(
                    baseColor.rgb,
                    normal,
                    viewDir,
                    _Shininess,
                    _SpecularStrength,
                    _ReflectionStrength
                );


                return half4(finalColor, outerAlpha);
            }

            ENDHLSL
        }
    }
}

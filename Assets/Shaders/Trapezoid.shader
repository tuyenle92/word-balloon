Shader "Custom/Trapezoid"
{
    Properties
    {
        _BaseColor("Base Color", Color) = (1, 1, 1, 1)
        _PointA("Point A", Vector) = (0, 0, 0, 0)
        _PointB("Point B", Vector) = (0.3, 0, 0, 0)
        _PointC("Point C", Vector) = (0.5, 1, 0, 0)
        _PointD("Point D", Vector) = (1, 0.5, 0, 0)
         _Shininess("Shininess", Range(1, 128)) = 32
        _SpecularStrength("Specular Strength", Range(0, 1)) = 0.4
        _ReflectionStrength("Reflection Strength", Range(0, 1)) = 0.2
        _SurfaceNormal("Surface Normal", Vector) = (0, 0.5, 1, 0)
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
                float4 _BaseColor;
                float4 _PointA;
                float4 _PointB;
                float4 _PointC;
                float4 _PointD;
                float _Shininess;
                float _SpecularStrength;
                float _ReflectionStrength;
                float4 _SurfaceNormal;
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


            float EdgeDistance(float2 p, float2 a, float2 b)
            {
                float2 edge = b - a;
                float2 normal = normalize(float2(edge.y, -edge.x));

                return dot(p - a, normal);
            }

            float Trapezoid(
                float2 p,
                float2 a,
                float2 b,
                float2 c,
                float2 d)
            {
                float d1 = EdgeDistance(p, a, b);
                float d2 = EdgeDistance(p, b, d);
                float d3 = EdgeDistance(p, d, c);
                float d4 = EdgeDistance(p, c, a);

                return max(max(d1, d2), max(d3, d4));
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
                float2 p = input.uv;

                float3 normalOS = normalize(_SurfaceNormal.xyz);
                float3 normal = TransformObjectToWorldNormal(normalOS);

                float3 viewDir = float3(0, 0, 1);

                float d = Trapezoid(
                    p,
                    _PointA.xy,
                    _PointB.xy,
                    _PointC.xy,
                    _PointD.xy
                );

                clip(-d);
                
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

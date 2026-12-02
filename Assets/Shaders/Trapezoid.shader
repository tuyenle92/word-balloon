Shader "Custom/Trapezoid"
{
    Properties
    {
        _Color("Color", Color) = (1, 1, 1, 1)
        _PointA("Point A", Vector) = (0, 0.3, 0, 0)
        _PointB("Point B", Vector) = (1, 0, 0, 0)
        _PointC("Point C", Vector) = (0, 1, 0, 0)
        _PointD("Point D", Vector) = (1, 0.5, 0, 0)
         _Shininess("Shininess", Range(1, 128)) = 32
        _SpecularStrength("Specular Strength", Range(0, 1)) = 0.4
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

            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float2 _PointA;
                float2 _PointB;
                float2 _PointC;
                float2 _PointD;
                float _Shininess;
                float _SpecularStrength;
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


            float Trapezoid(float2 p, float2 a, float2 b, float2 c, float2 d)
            {
                float m1 = (b.y - a.y) / (b.x - a.x);
                float m2 = (d.y - c.y) / (d.x - c.x);

                // Bottom edge: keep above
                float d1 = a.y + m1 * (p.x - a.x) - p.y;

                // Top edge: keep below
                float d2 = p.y - c.y - m2 * (p.x - c.x);

                // Left edge: keep right
                float d3 = a.x - p.x;

                // Right edge: keep left
                float d4 = p.x - b.x;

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

                float d = Trapezoid(
                    p,
                    _PointA.xy,
                    _PointB.xy,
                    _PointC.xy,
                    _PointD.xy
                );

                clip(-d);

                return _Color * input.color;
            }
            ENDHLSL
        }
    }
}

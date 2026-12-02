Shader "Custom/Capsule"
{
    Properties
    {
        _Color("Color", Color) = (1, 1, 1, 1)
        _Size("Size", Range(1, 5)) = 1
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
                float _Size;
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
                float2 p = input.uv * 2 - 1;

                float w = 0.5;;
                float h = 0.3;

                float d1 = Rectangle(p, float2(w, h));
                float d2 = Circle(p, float2(w, 0), h);
                float d3 = Circle(p, float2(-w, 0), h);
                float d = min(d1, min(d2, d3));

                clip(-d);

                return _Color * input.color;
            }
            ENDHLSL
        }
    }
}

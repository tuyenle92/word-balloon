Shader "Custom/Moon"
{
Properties
    {
        _Color("Moon Color", Color) = (0.863, 0.890, 0.929, 1)
        _MariaColor("Maria Color", Color) = (0.471, 0.518, 0.580, 1)
        _SurfaceContrast("Surface Contrast", Range(0, 1)) = 0.7
        _Radius("Moon Radius", Range(0.01, 0.4)) = 0.15
    }

    SubShader
    {
        Tags
        {
            "RenderPipeline" = "UniversalPipeline"
            "Queue" = "Transparent"
            "RenderType" = "Transparent"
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

            float _EnvironmentDaylight;

            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float4 _MariaColor;
                float _SurfaceContrast;
                float _Radius;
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
            
            float Hash(float2 p)
            {
                return frac(
                    sin(dot(p, float2(127.1, 311.7)))
                    * 43758.5453
                );
            }

            float Noise(float2 p)
            {
                float2 i = floor(p);
                float2 f = frac(p);

                float a = Hash(i);
                float b = Hash(i + float2(1, 0));
                float c = Hash(i + float2(0, 1));
                float d = Hash(i + float2(1, 1));

                float2 u = f * f * (3.0 - 2.0 * f);

                return lerp(
                    lerp(a, b, u.x),
                    lerp(c, d, u.x),
                    u.y
                );
            }

            float LunarNoise(float2 p)
            {
                float value = 0.0;

                value += 0.500 * Noise(p * 3.0);
                value += 0.250 * Noise(p * 6.0);
                value += 0.125 * Noise(p * 12.0);
                value += 0.075 * Noise(p * 24.0);
                value += 0.050 * Noise(p * 48.0);

                return value;
            }

            Varyings vert(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = input.uv.xy;
                output.color = input.color;
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                float2 p = input.uv - 0.5;

                float d = Circle(p, float2(0, 0), _Radius);

                // Anti-aliased silhouette
                float edge = max(fwidth(d), 0.00001);
                float alpha = 1.0 - smoothstep(-edge, edge, d);

                // Normalize coordinates relative to the Moon radius
                float2 q = p / _Radius;

                // Generate lunar surface details
                float noise = LunarNoise(q);

                float maria = smoothstep(0.35, 0.65, noise);

                float3 finalColor = lerp(
                    _Color.rgb,
                    _MariaColor.rgb,
                    maria * _SurfaceContrast
                );

                float visibility = 1 - smoothstep(0.3, 0.8, _EnvironmentDaylight);

                return half4(finalColor, visibility * alpha * _Color.a);
            }
            ENDHLSL
        }
    }
}

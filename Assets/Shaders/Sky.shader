Shader "Custom/Sky"
{
    SubShader
    {
        Tags
        {
            "Queue" = "Background"
            "RenderPipeline" = "UniversalPipeline"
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
            #include "Includes/Environment.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float4 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = input.uv.xy;
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                return half4(SampleSky(input.uv.y), 1.0);
            }
            ENDHLSL
        }
    }
}

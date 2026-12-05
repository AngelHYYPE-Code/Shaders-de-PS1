Shader "Custom/PSX_VertexSnap"
{
    Properties
    {
        _Color ("Color", Color) = (1,1,1,1)
        _MainTex ("Albedo", 2D) = "white" {}
        _SnapResolution ("Snap Resolution", Vector) = (320,240,0,0)
    }

    SubShader
    {
        Tags
        {
            "RenderType"="Opaque"
            "Queue"="Geometry"
        }

        Pass
        {
            CGPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            sampler2D _MainTex;
            float4 _MainTex_ST;
            fixed4 _Color;
            float4 _SnapResolution;

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float4 pos : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            v2f vert(appdata v)
            {
                v2f o;

                float4 clipPos = UnityObjectToClipPos(v.vertex);

                float2 resolution = max(_SnapResolution.xy, float2(1,1));

                float2 grid = resolution * 0.5;

                float2 ndc = clipPos.xy / clipPos.w;

                ndc = floor(ndc * grid + 0.5) / grid;

                clipPos.xy = ndc * clipPos.w;

                o.pos = clipPos;
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);

                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                return tex2D(_MainTex, i.uv) * _Color;
            }

            ENDCG
        }
    }

    FallBack "Unlit/Texture"

    // AngelHYYPE es el mejor suscribete jeje
}

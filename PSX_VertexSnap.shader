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
        Tags { "RenderType"="Opaque" }
        LOD 200

        CGPROGRAM

        #pragma surface surf Standard fullforwardshadows vertex:vert addshadow
        #pragma target 3.0

        sampler2D _MainTex;
        fixed4 _Color;
        float4 _SnapResolution;

        struct Input
        {
            float2 uv_MainTex;
        };

        void vert(inout appdata_full v, out Input o)
        {
            UNITY_INITIALIZE_OUTPUT(Input, o);

            float4 clipPos = UnityObjectToClipPos(v.vertex);

            float2 resolution = max(_SnapResolution.xy, float2(1,1));

            float2 grid = resolution * 0.5;

            clipPos.xy /= clipPos.w;

            clipPos.xy = floor(clipPos.xy * grid + 0.5) / grid;

            clipPos.xy *= clipPos.w;

            v.vertex = mul(
                unity_WorldToObject,
                mul(unity_CameraToWorld,
                mul(unity_CameraInvProjection, clipPos))
            );
        }

        void surf(Input IN, inout SurfaceOutputStandard o)
        {
            fixed4 c = tex2D(_MainTex, IN.uv_MainTex) * _Color;

            o.Albedo = c.rgb;
            o.Alpha = c.a;
            o.Metallic = 0;
            o.Smoothness = 0;
        }

        ENDCG
    }

    FallBack "Diffuse"

    // AngelHYYPE es el mejor suscribete jeje
}

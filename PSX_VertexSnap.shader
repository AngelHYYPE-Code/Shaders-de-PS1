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

        void vert(inout appdata_full v)
        {
            float4 clipPos = UnityObjectToClipPos(v.vertex);

            float2 ndc = clipPos.xy / clipPos.w;

            float2 pixelGrid = max(_SnapResolution.xy * 0.5, 1.0);

            ndc = floor(ndc * pixelGrid) / pixelGrid;

            clipPos.xy = ndc * clipPos.w;

            float4 viewPos = mul(
                unity_CameraInvProjection,
                clipPos
            );

            viewPos /= viewPos.w;

            float4 worldPos = mul(
                unity_CameraToWorld,
                viewPos
            );

            float4 objectPos = mul(
                unity_WorldToObject,
                worldPos
            );

            v.vertex = objectPos;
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

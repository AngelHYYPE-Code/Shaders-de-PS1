Shader "Custom/PSX_VHS"
{
    Properties
    {
        _MainTex ("Render Texture", 2D) = "white" {}

        _Distortion ("Distortion", Range(0, 0.1)) = 0.012
        _Noise ("Noise", Range(0, 1)) = 0.12
        _Static ("Static", Range(0, 1)) = 0.08
        _Scanlines ("Scanlines", Range(0, 1)) = 0.25
        _Chromatic ("Chromatic Aberration", Range(0, 0.02)) = 0.003
        _Flicker ("Flicker", Range(0, 1)) = 0.08
    }

    SubShader
    {
        Tags
        {
            "Queue"="Transparent"
            "RenderType"="Transparent"
        }

        Cull Off
        ZWrite Off
        ZTest Always

        Blend SrcAlpha OneMinusSrcAlpha

        Pass
        {
            CGPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            sampler2D _MainTex;
            float4 _MainTex_ST;

            float _Distortion;
            float _Noise;
            float _Static;
            float _Scanlines;
            float _Chromatic;
            float _Flicker;

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                fixed4 color : COLOR;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float2 uv : TEXCOORD0;
                fixed4 color : COLOR;
            };

            float randomNoise(float2 p)
            {
                return frac(
                    sin(dot(p, float2(12.9898, 78.233)))
                    * 43758.5453
                );
            }

            v2f vert(appdata v)
            {
                v2f o;

                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                o.color = v.color;

                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                float2 uv = i.uv;

                float time = _Time.y;

                float lineNoise = randomNoise(
                    float2(floor(uv.y * 120.0), floor(time * 12.0))
                );

                float distortion =
                    (lineNoise - 0.5) * _Distortion;

                uv.x += distortion;

                // chromatic aberration
                float2 chroma = float2(_Chromatic, 0);

                fixed r = tex2D(_MainTex, uv + chroma).r;
                fixed g = tex2D(_MainTex, uv).g;
                fixed b = tex2D(_MainTex, uv - chroma).b;

                fixed3 color = fixed3(r, g, b);

                float noise = randomNoise(
                    floor(uv * float2(320, 240))
                    + floor(time * 24.0)
                );

                color += (noise - 0.5) * _Noise;

                float scan = sin(uv.y * 240.0 * 3.14159);

                color *= 1.0 - abs(scan) * _Scanlines;

                // static
                float staticNoise = randomNoise(
                    floor(uv * float2(640, 480))
                    + floor(time * 30.0)
                );

                color = lerp(
                    color,
                    staticNoise.xxx,
                    _Static * staticNoise
                );

                float flicker = 1.0 -
                    randomNoise(float2(floor(time * 15.0), 1.0))
                    * _Flicker;

                color *= flicker;

                return fixed4(color, 1.0) * i.color;
            }

            ENDCG
        }
    }
}

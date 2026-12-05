Shader "Custom/PSX_VHS"
{
    Properties
    {
        _MainTex("Texture", 2D) = "white" {}
        _Distortion("Distortion Amount", Range(0, 0.02)) = 0.005
        _NoiseIntensity("Noise Intensity", Range(0,1)) = 0.2
        _Scanlines("Scanline Strength", Range(0,1)) = 0.3
        _Chromatic("Chromatic Aberration", Range(0,2)) = 0.5
    }

        SubShader
        {
            Tags { "Queue" = "Transparent" "RenderType" = "Opaque" }
            Lighting Off
            ZWrite Off
            Cull Off

            Pass
            {
                ZTest Always
                ZWrite Off
                Cull Off
                Fog { Mode Off }

                CGPROGRAM
                #pragma vertex vert
                #pragma fragment frag
                #include "UnityCG.cginc"

                sampler2D _MainTex;
                float4 _MainTex_TexelSize;

                float _Distortion;
                float _NoiseIntensity;
                float _Scanlines;
                float _Chromatic;

                struct v2f {
                    float4 pos : SV_POSITION;
                    float2 uv  : TEXCOORD0;
                };

                v2f vert(appdata_img v)
                {
                    v2f o;
                    o.pos = UnityObjectToClipPos(v.vertex);
                    o.uv = v.texcoord;
                    return o;
                }

                float rand(float2 co)
                {
                    return frac(sin(dot(co, float2(12.9898, 78.233))) * 43758.5453);
                }

                fixed4 frag(v2f i) : SV_Target
                {
                    float time = _Time.y * 60.0;

                
                float warp = sin(i.uv.y * 120.0 + time * 2.0) * _Distortion;
                float noiseWarp = (rand(float2(i.uv.y * 50.0, time)) - 0.5) * (_Distortion * 2.0);
                float2 uvWarp = i.uv + float2(warp + noiseWarp, 0.0);

                float topZone = smoothstep(0.0, 0.15, i.uv.y);        
                float bottomZone = 1.0 - smoothstep(0.85, 1.0, i.uv.y); 
                float edgeMask = topZone + bottomZone;

                if (edgeMask > 0.0)
                {
                    float edgeWarp = sin(i.uv.y * 500.0 + time * 15.0) * (_Distortion * 10.0);
                    float jitter = (rand(float2(time * 3.0, i.uv.y * 300.0)) - 0.5) * (_Distortion * 15.0);

                    uvWarp.x += (edgeWarp + jitter) * edgeMask; 
                }

                float2 offset = float2(_Chromatic * 0.001, 0.0);

                float r = tex2D(_MainTex, uvWarp + offset).r;
                float g = tex2D(_MainTex, uvWarp).g;
                float b = tex2D(_MainTex, uvWarp - offset).b;

                float3 col = float3(r, g, b);
                float scan = sin(i.uv.y * 3000.0) * 0.5 + 0.5;
                col *= (1.0 - scan * _Scanlines);

                float n = rand(i.uv * time);
                col += (n - 0.5) * _NoiseIntensity;

                return float4(col, 1.0);
            }

            ENDCG
        }
        }
}

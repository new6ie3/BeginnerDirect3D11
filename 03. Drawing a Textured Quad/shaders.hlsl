
// Input Assembler에서 전달받는 정점 데이터
struct VS_Input {
    float2 pos : POS;
    float2 uv : TEX;
};

// Vertex Shader에서 출력하는 데이터
struct VS_Output {
    float4 pos : SV_POSITION;
    float2 uv : TEXCOORD;
};

// t0 슬롯에 바인딩된 텍스처 리소스
// s0 슬롯에 바인딩된 텍스처 샘플링 규칙
Texture2D    mytexture : register(t0);
SamplerState mysampler : register(s0);

// 정점마다 실행되는 Vertex Shader
VS_Output vs_main(VS_Input input)
{
    VS_Output output;

    // 2차원 위치를 4차원 클립 공간 좌표로 변환
    output.pos = float4(input.pos, 0.0f, 1.0f);
    output.uv = input.uv;
    return output;
}

// Rasterizer에서 클리핑, 원근 나눗셈,
// 뷰포트 변환, 래스터화 및 UV 보간을 자동으로 수행
// 픽셀의 출력 색상을 결정하는 Pixel Shader
float4 ps_main(VS_Output input) : SV_Target
{
    return mytexture.Sample(mysampler, input.uv);   
}

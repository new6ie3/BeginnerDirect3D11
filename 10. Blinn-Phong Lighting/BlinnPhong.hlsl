
cbuffer vsConstants : register(b0)
{
    float4x4 modelViewProj;
    float4x4 modelView;
    float3x3 normalMatrix;
};

struct DirectionalLight
{
    float4 dirEye; //NOTE: Direction *towards* the light
    float4 color;
};

struct PointLight
{
    float4 posEye;
    float4 color;
};

// Create Constant Buffer for our Blinn-Phong vertex shader
cbuffer fsConstants : register(b0)
{
    DirectionalLight dirLight;
    PointLight pointLights[2];
};

struct VS_Input {
    float3 pos : POS;
    float2 uv : TEX;
    float3 norm : NORM;
};

struct VS_Output {
    float4 pos : SV_POSITION;
    float3 posEye : POSITION;
    float3 normalEye : NORMAL;
    float2 uv : TEXCOORD;
};

Texture2D    mytexture : register(t0);
SamplerState mysampler : register(s0);

VS_Output vs_main(VS_Input input)
{
    VS_Output output;
    output.pos = mul(float4(input.pos, 1.0f), modelViewProj);
    output.posEye = mul(float4(input.pos, 1.0f), modelView).xyz;
    output.normalEye = mul(input.norm, normalMatrix);
    output.uv = input.uv;
    return output;
}

// Blinn-Phong Lighting
// 
// Blinn-Phong은 물체 표면에 빛이 반사되는 현상을 표현하는 조명 모델입니다.
// 환경광(Ambient), 난반사광(Diffuse), 정반사광(Specular)을
// 각각 계산한 후 합산하여 물체 표면의 밝기를 결정합니다.
//
// 기존 Phong 모델은 반사 벡터와 카메라 방향 벡터를 이용하지만,
// Blinn-Phong 모델은 광원 방향 벡터와 카메라 방향 벡터 사이의
// 하프 벡터(Halfway Vector)를 이용하여 정반사광을 계산합니다.
//
// 하프 벡터가 법선 벡터와 가까울수록 강한 정반사가 발생합니다.

float4 ps_main(VS_Output input) : SV_Target
{
    float3 diffuseColor = mytexture.Sample(mysampler, input.uv).xyz;

    float3 fragToCamDir = normalize(-input.posEye);
    
    // Directional Light
    float3 dirLightIntensity;
    {
        float ambientStrength = 0.1;
        float specularStrength = 0.9;
        float specularExponent = 100;
        float3 lightDirEye = dirLight.dirEye.xyz;
        float3 lightColor = dirLight.color.xyz;

        // 환경광
        // 물체에 일정한 밝기를 부여합니다.
        float3 iAmbient = ambientStrength;

        // 난반사광
        // 법선 벡터와 광원 방향 벡터의 내적을 이용하여
        // 물체 표면이 빛을 받는 정도를 계산합니다.
        // 뒤에 영역일 경우는 빛이 안닿는 곳이기때문에 0으로 처리합니다.
        float diffuseFactor = max(0.0, dot(input.normalEye, lightDirEye));  

        float3 iDiffuse = diffuseFactor;

        // 정반사광
        // 하프 벡터가 노멀 벡터에 가까울 수 록 정반사가 더 크게 일어납니다.
        // 광원 방향 벡터와 카메라 방향 벡터를 더한 후 정규화하여
        // 두 벡터 사이의 중간 방향인 하프 벡터를 구합니다.
        float3 halfwayEye = normalize(fragToCamDir + lightDirEye);

        // 하프 벡터와 법선 벡터의 내적을 구합니다.
        // 두 벡터의 방향이 가까울수록 정반사광이 강해집니다.
        float specularFactor = max(0.0, dot(halfwayEye, input.normalEye));
        float3 iSpecular = specularStrength * pow(specularFactor, 2*specularExponent);

        // 최종 물체의 밝기를 계산합니다.
        dirLightIntensity = (iAmbient + iDiffuse + iSpecular) * lightColor;
    }

    // Point Light
    float3 pointLightIntensity = float3(0,0,0);
    for(int i=0; i<2; ++i)
    {
        float ambientStrength = 0.1;
        float specularStrength = 0.9;
        float specularExponent = 100;
        float3 lightDirEye = pointLights[i].posEye.xyz - input.posEye;
        float inverseDistance = 1 / length(lightDirEye);
        lightDirEye *= inverseDistance; //normalise
        float3 lightColor = pointLights[i].color.xyz;

        float3 iAmbient = ambientStrength;

        float diffuseFactor = max(0.0, dot(input.normalEye, lightDirEye));
        float3 iDiffuse = diffuseFactor;

        float3 halfwayEye = normalize(fragToCamDir + lightDirEye);
        float specularFactor = max(0.0, dot(halfwayEye, input.normalEye));
        float3 iSpecular = specularStrength * pow(specularFactor, 2*specularExponent);

        pointLightIntensity += (iAmbient + iDiffuse + iSpecular) * lightColor * inverseDistance;
    }

    // 방향광과 점광원의 조명 세기를 합산한 후
    // 텍스처의 색상과 곱하여 최종 픽셀 색상을 계산합니다.
    float3 result = (dirLightIntensity + pointLightIntensity) * diffuseColor;

    return float4(result, 1.0);
}

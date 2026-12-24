#version 320 es
precision mediump float;
precision highp int;

layout(binding = 0, std140) uniform type_MikuPanUniforms
{
    layout(row_major) highp mat4 model;
    layout(row_major) highp mat4 view;
    layout(row_major) highp mat4 projection;
    layout(row_major) highp mat4 mvp;
    layout(row_major) highp mat4 modelView;
    layout(row_major) highp mat4 viewProj;
    layout(row_major) highp mat4 uShadowMatrix;
    layout(row_major) highp mat4 uWorldClipView;
    layout(row_major) highp mat3 normalMatrix;
    layout(row_major) highp mat3 viewNormalMatrix;
    highp vec4 uColor;
    highp vec4 uFog;
    highp vec4 uFogColor;
    highp vec4 uShadowSize;
    highp vec4 uTextureSize;
    highp vec4 uOutputSize;
    highp vec4 uPhotoNegativeContentRect;
    highp vec4 uPhotoNegativeRect;
    highp vec4 uFramebufferUvOffset;
    highp vec4 uFramebufferUvScale;
    highp vec4 uFramebufferContentUvMax;
    highp vec4 uRenderSize;
    highp vec4 uParams0;
    highp vec4 uCrt0;
    highp vec4 uCrt1;
    highp vec4 uCrt2;
    highp vec4 uCrt3;
    highp vec4 uParams1;
    highp vec4 uPs2Feedback;
    highp vec4 uScreenNegative;
    ivec4 uFlags0;
    ivec4 uFlags1;
    ivec4 uFlags2;
    ivec4 uPadFlags;
    highp vec4 uHdrOutput;
    ivec4 uFlags3;
} MikuPanUniforms;

layout(binding = 1, std140) uniform type_LightBlock
{
    highp vec4 uAmbient;
    ivec4 uParCount;
    highp vec4 uParDir[3];
    highp vec4 uParDiffuse[3];
    highp vec4 uParSpecular[3];
    highp vec4 uParHalfway[3];
    ivec4 uPointCount;
    highp vec4 uPointPos[3];
    highp vec4 uPointDiffuse[3];
    highp vec4 uPointSpecular[3];
    highp vec4 uPointPower[3];
    ivec4 uSpotCount;
    highp vec4 uSpotPos[3];
    highp vec4 uSpotDir[3];
    highp vec4 uSpotDiffuse[3];
    highp vec4 uSpotSpecular[3];
    highp vec4 uSpotPower[3];
    highp vec4 uSpotIntens[3];
    highp vec4 uMaterialAlpha;
} LightBlock;

layout(binding = 2, std140) uniform type_MaterialBlock
{
    highp vec4 uMatAmbient;
    highp vec4 uMatDiffuse;
    highp vec4 uMatSpecular;
    highp vec4 uMatEmission;
} MaterialBlock;

uniform highp sampler2D SPIRV_Cross_CombineduTextureuTextureSampler;

layout(location = 0) in highp vec2 in_var_TEXCOORD0;
layout(location = 2) in highp vec4 in_var_TEXCOORD2;
layout(location = 0) out highp vec4 out_var_SV_Target0;

void main()
{
    highp vec4 _47 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, in_var_TEXCOORD0);
    highp vec4 _48 = _47 * in_var_TEXCOORD2;
    highp float _49 = _48.w;
    if (_49 <= 0.0)
    {
        discard;
    }
    out_var_SV_Target0 = vec4(_49);
}


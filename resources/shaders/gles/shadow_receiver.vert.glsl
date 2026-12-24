#version 320 es

layout(binding = 0, std140) uniform type_MikuPanUniforms
{
    layout(row_major) mat4 model;
    layout(row_major) mat4 view;
    layout(row_major) mat4 projection;
    layout(row_major) mat4 mvp;
    layout(row_major) mat4 modelView;
    layout(row_major) mat4 viewProj;
    layout(row_major) mat4 uShadowMatrix;
    layout(row_major) mat4 uWorldClipView;
    layout(row_major) mat3 normalMatrix;
    layout(row_major) mat3 viewNormalMatrix;
    vec4 uColor;
    vec4 uFog;
    vec4 uFogColor;
    vec4 uShadowSize;
    vec4 uTextureSize;
    vec4 uOutputSize;
    vec4 uPhotoNegativeContentRect;
    vec4 uPhotoNegativeRect;
    vec4 uFramebufferUvOffset;
    vec4 uFramebufferUvScale;
    vec4 uFramebufferContentUvMax;
    vec4 uRenderSize;
    vec4 uParams0;
    vec4 uCrt0;
    vec4 uCrt1;
    vec4 uCrt2;
    vec4 uCrt3;
    vec4 uParams1;
    vec4 uPs2Feedback;
    vec4 uScreenNegative;
    ivec4 uFlags0;
    ivec4 uFlags1;
    ivec4 uFlags2;
    ivec4 uPadFlags;
    vec4 uHdrOutput;
    ivec4 uFlags3;
} MikuPanUniforms;

layout(binding = 1, std140) uniform type_LightBlock
{
    vec4 uAmbient;
    ivec4 uParCount;
    vec4 uParDir[3];
    vec4 uParDiffuse[3];
    vec4 uParSpecular[3];
    vec4 uParHalfway[3];
    ivec4 uPointCount;
    vec4 uPointPos[3];
    vec4 uPointDiffuse[3];
    vec4 uPointSpecular[3];
    vec4 uPointPower[3];
    ivec4 uSpotCount;
    vec4 uSpotPos[3];
    vec4 uSpotDir[3];
    vec4 uSpotDiffuse[3];
    vec4 uSpotSpecular[3];
    vec4 uSpotPower[3];
    vec4 uSpotIntens[3];
    vec4 uMaterialAlpha;
} LightBlock;

layout(binding = 2, std140) uniform type_MaterialBlock
{
    vec4 uMatAmbient;
    vec4 uMatDiffuse;
    vec4 uMatSpecular;
    vec4 uMatEmission;
} MaterialBlock;

layout(location = 0) in vec4 in_var_TEXCOORD0;
layout(location = 0) out vec4 out_var_TEXCOORD0;

highp mat4 spvWorkaroundRowMajor(highp mat4 wrap) { return wrap; }
mediump mat4 spvWorkaroundRowMajorMP(mediump mat4 wrap) { return wrap; }

void main()
{
    vec4 _43 = vec4(in_var_TEXCOORD0.xyz, 1.0) * spvWorkaroundRowMajor(MikuPanUniforms.model);
    vec4 _49 = (_43 * spvWorkaroundRowMajor(MikuPanUniforms.view)) * spvWorkaroundRowMajor(MikuPanUniforms.projection);
    _49.z = 0.5 * (_49.z + _49.w);
    gl_Position = _49;
    out_var_TEXCOORD0 = _43 * spvWorkaroundRowMajor(MikuPanUniforms.uShadowMatrix);
    gl_Position.z = 2.0 * gl_Position.z - gl_Position.w;
}


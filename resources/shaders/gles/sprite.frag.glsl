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
    highp vec4 _71 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, in_var_TEXCOORD0);
    highp vec4 _119;
    if (MikuPanUniforms.uPadFlags.z != 0)
    {
        highp vec2 _81 = vec2(1.0) / mix(mix(max(MikuPanUniforms.uTextureSize.xy, vec2(1.0)), vec2(1.0), isnan(MikuPanUniforms.uTextureSize.xy)), MikuPanUniforms.uTextureSize.xy, isnan(vec2(1.0)));
        highp float _85 = _81.x;
        highp float _103 = _81.y;
        _119 = ((((_71 * 0.4000000059604644775390625) + (texture(SPIRV_Cross_CombineduTextureuTextureSampler, in_var_TEXCOORD0 + vec2(_85, 0.0)) * 0.1500000059604644775390625)) + (texture(SPIRV_Cross_CombineduTextureuTextureSampler, in_var_TEXCOORD0 + vec2(-_85, 0.0)) * 0.1500000059604644775390625)) + (texture(SPIRV_Cross_CombineduTextureuTextureSampler, in_var_TEXCOORD0 + vec2(0.0, _103)) * 0.1500000059604644775390625)) + (texture(SPIRV_Cross_CombineduTextureuTextureSampler, in_var_TEXCOORD0 + vec2(0.0, -_103)) * 0.1500000059604644775390625);
    }
    else
    {
        _119 = _71;
    }
    highp vec4 _120 = _119 * in_var_TEXCOORD2;
    highp vec4 _133;
    if (MikuPanUniforms.uParams1.y > 0.001000000047497451305389404296875)
    {
        highp vec3 _127 = _120.xyz;
        highp vec3 _131 = mix(_127, clamp(vec3(0.3764705955982208251953125) - _127, vec3(0.0), vec3(1.0)), vec3(clamp(MikuPanUniforms.uParams1.y, 0.0, 1.0)));
        _133 = vec4(_131.x, _131.y, _131.z, _120.w);
    }
    else
    {
        _133 = _120;
    }
    if (_133.w <= 0.0)
    {
        discard;
    }
    highp vec4 _151;
    if (MikuPanUniforms.uFlags3.y != 0)
    {
        highp vec3 _149 = pow(mix(mix(max(_133.xyz, vec3(0.0)), vec3(0.0), isnan(_133.xyz)), _133.xyz, isnan(vec3(0.0))), vec3(2.2000000476837158203125)) * (isnan(0.00999999977648258209228515625) ? MikuPanUniforms.uHdrOutput.x : (isnan(MikuPanUniforms.uHdrOutput.x) ? 0.00999999977648258209228515625 : max(MikuPanUniforms.uHdrOutput.x, 0.00999999977648258209228515625)));
        _151 = vec4(_149.x, _149.y, _149.z, _133.w);
    }
    else
    {
        _151 = _133;
    }
    out_var_SV_Target0 = _151;
}


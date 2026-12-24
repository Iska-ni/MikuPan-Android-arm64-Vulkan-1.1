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

uniform highp samplerBuffer uBonePalette;

layout(location = 0) in vec4 in_var_TEXCOORD0;
layout(location = 1) in vec4 in_var_TEXCOORD1;
layout(location = 2) in vec4 in_var_TEXCOORD2;
layout(location = 3) in vec4 in_var_TEXCOORD3;
layout(location = 4) in vec2 in_var_TEXCOORD4;
layout(location = 0) out vec2 out_var_TEXCOORD0;
layout(location = 1) out vec4 out_var_TEXCOORD1;
layout(location = 2) out vec4 out_var_TEXCOORD2;
layout(location = 3) out vec4 out_var_TEXCOORD3;
layout(location = 4) out vec3 out_var_TEXCOORD4;
layout(location = 5) out vec3 out_var_TEXCOORD5;

highp mat4 spvWorkaroundRowMajor(highp mat4 wrap) { return wrap; }
mediump mat4 spvWorkaroundRowMajorMP(mediump mat4 wrap) { return wrap; }

void main()
{
    uint _94 = uint(in_var_TEXCOORD1.w + 0.5);
    uint _98 = (_94 & 255u) * 4u;
    uint _123 = ((_94 >> 8u) & 255u) * 4u;
    vec3 _150 = (((((texelFetch(uBonePalette, int(_98)).xyz * in_var_TEXCOORD0.x) + (texelFetch(uBonePalette, int(_98 + 1u)).xyz * in_var_TEXCOORD0.y)) + (texelFetch(uBonePalette, int(_98 + 2u)).xyz * in_var_TEXCOORD0.z)) + texelFetch(uBonePalette, int(_98 + 3u)).xyz) * in_var_TEXCOORD0.w) + (((((texelFetch(uBonePalette, int(_123)).xyz * in_var_TEXCOORD1.x) + (texelFetch(uBonePalette, int(_123 + 1u)).xyz * in_var_TEXCOORD1.y)) + (texelFetch(uBonePalette, int(_123 + 2u)).xyz * in_var_TEXCOORD1.z)) + texelFetch(uBonePalette, int(_123 + 3u)).xyz) * (1.0 - in_var_TEXCOORD0.w));
    vec4 _154 = vec4(_150, 1.0);
    bool _157 = in_var_TEXCOORD3.w < 0.0;
    float _162;
    if (_157)
    {
        _162 = (-1.0) - in_var_TEXCOORD3.w;
    }
    else
    {
        _162 = in_var_TEXCOORD3.w;
    }
    uint _164 = uint(_162 + 0.5);
    float _173;
    if (_157)
    {
        _173 = in_var_TEXCOORD2.w;
    }
    else
    {
        _173 = in_var_TEXCOORD0.w;
    }
    uint _177 = (_164 & 255u) * 4u;
    uint _197 = ((_164 >> 8u) & 255u) * 4u;
    vec4 _232 = _154 * spvWorkaroundRowMajor(MikuPanUniforms.view);
    vec4 _233 = _232 * spvWorkaroundRowMajor(MikuPanUniforms.projection);
    _233.z = 0.5 * (_233.z + _233.w);
    vec3 _248 = normalize(vec4((((((texelFetch(uBonePalette, int(_177)).xyz * in_var_TEXCOORD2.x) + (texelFetch(uBonePalette, int(_177 + 1u)).xyz * in_var_TEXCOORD2.y)) + (texelFetch(uBonePalette, int(_177 + 2u)).xyz * in_var_TEXCOORD2.z)) * _173) + ((((texelFetch(uBonePalette, int(_197)).xyz * in_var_TEXCOORD3.x) + (texelFetch(uBonePalette, int(_197 + 1u)).xyz * in_var_TEXCOORD3.y)) + (texelFetch(uBonePalette, int(_197 + 2u)).xyz * in_var_TEXCOORD3.z)) * (1.0 - in_var_TEXCOORD2.w))) * texelFetch(uBonePalette, int(_177 + 3u)).w, 1.0).xyz * mat3(spvWorkaroundRowMajor(MikuPanUniforms.view)[0].xyz, spvWorkaroundRowMajor(MikuPanUniforms.view)[1].xyz, spvWorkaroundRowMajor(MikuPanUniforms.view)[2].xyz));
    vec4 _252 = vec4(_248, 1.0);
    vec3 _398;
    if (MikuPanUniforms.uFlags0.w == 1)
    {
        vec3 _260 = normalize(_252.xyz);
        vec3 _265;
        _265 = LightBlock.uAmbient.xyz;
        for (int _268 = 0; _268 < LightBlock.uParCount.x; )
        {
            float _277 = dot(_260, LightBlock.uParDir[_268].xyz);
            float _282 = dot(_260, LightBlock.uParHalfway[_268].xyz);
            _265 = (_265 + (LightBlock.uParDiffuse[_268].xyz * (isnan(0.0) ? _277 : (isnan(_277) ? 0.0 : max(_277, 0.0))))) + (LightBlock.uParSpecular[_268].xyz * pow(isnan(0.0) ? _282 : (isnan(_282) ? 0.0 : max(_282, 0.0)), 4.0));
            _268++;
            continue;
        }
        vec3 _295;
        _295 = _265;
        vec3 _296;
        for (int _298 = 0; _298 < LightBlock.uPointCount.x; _295 = _296, _298++)
        {
            vec3 _309 = LightBlock.uPointPos[_298].xyz - _232.xyz;
            float _310 = dot(_309, _309);
            if (_310 <= 0.0)
            {
                _296 = _295;
                continue;
            }
            float _314 = inversesqrt(_310);
            float _316 = dot(_260, _309 * _314);
            float _321 = ((isnan(0.0) ? _316 : (isnan(_316) ? 0.0 : max(_316, 0.0))) * LightBlock.uPointPower[_298].x) * _314;
            float _322 = isnan(1.0) ? _321 : (isnan(_321) ? 1.0 : min(_321, 1.0));
            float _328 = _322 * _322;
            float _329 = _328 * _328;
            _296 = (_295 + (LightBlock.uPointDiffuse[_298].xyz * _322)) + (LightBlock.uPointSpecular[_298].xyz * (_329 * _329));
        }
        vec3 _337;
        _337 = _295;
        vec3 _338;
        for (int _340 = 0; _340 < LightBlock.uSpotCount.x; _337 = _338, _340++)
        {
            vec3 _351 = LightBlock.uSpotPos[_340].xyz - _232.xyz;
            float _352 = dot(_351, _351);
            if (_352 <= 0.0)
            {
                _338 = _337;
                continue;
            }
            float _356 = inversesqrt(_352);
            vec3 _357 = _351 * _356;
            float _362 = dot(_357, normalize(LightBlock.uSpotDir[_340].xyz));
            float _363 = isnan(0.0) ? _362 : (isnan(_362) ? 0.0 : max(_362, 0.0));
            float _364 = _363 * _363;
            float _367 = _364 - LightBlock.uSpotIntens[_340].x;
            float _372 = clamp((isnan(0.0) ? _367 : (isnan(_367) ? 0.0 : max(_367, 0.0))) * LightBlock.uSpotIntens[_340].y, 0.0, 1.0);
            if (_364 <= LightBlock.uSpotIntens[_340].x)
            {
                _338 = _337;
                continue;
            }
            float _376 = dot(_260, _357);
            float _381 = ((isnan(0.0) ? _376 : (isnan(_376) ? 0.0 : max(_376, 0.0))) * LightBlock.uSpotPower[_340].x) * _356;
            float _382 = isnan(1.0) ? _381 : (isnan(_381) ? 1.0 : min(_381, 1.0));
            float _389 = _382 * _382;
            float _390 = _389 * _389;
            _338 = (_337 + ((LightBlock.uSpotDiffuse[_340].xyz * _382) * _372)) + ((LightBlock.uSpotSpecular[_340].xyz * (_390 * _390)) * _372);
        }
        _398 = _337;
    }
    else
    {
        _398 = vec3(0.0);
    }
    gl_Position = _233;
    out_var_TEXCOORD0 = in_var_TEXCOORD4;
    out_var_TEXCOORD1 = _252;
    out_var_TEXCOORD2 = _232;
    out_var_TEXCOORD3 = _154;
    out_var_TEXCOORD4 = vec3(0.0);
    out_var_TEXCOORD5 = _398;
    gl_Position.z = 2.0 * gl_Position.z - gl_Position.w;
}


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
highp mat3 spvWorkaroundRowMajor(highp mat3 wrap) { return wrap; }
mediump mat3 spvWorkaroundRowMajorMP(mediump mat3 wrap) { return wrap; }

void main()
{
    uint _95 = uint(in_var_TEXCOORD1.w + 0.5);
    uint _99 = (_95 & 255u) * 4u;
    uint _124 = ((_95 >> 8u) & 255u) * 4u;
    vec3 _151 = (((((texelFetch(uBonePalette, int(_99)).xyz * in_var_TEXCOORD0.x) + (texelFetch(uBonePalette, int(_99 + 1u)).xyz * in_var_TEXCOORD0.y)) + (texelFetch(uBonePalette, int(_99 + 2u)).xyz * in_var_TEXCOORD0.z)) + texelFetch(uBonePalette, int(_99 + 3u)).xyz) * in_var_TEXCOORD0.w) + (((((texelFetch(uBonePalette, int(_124)).xyz * in_var_TEXCOORD1.x) + (texelFetch(uBonePalette, int(_124 + 1u)).xyz * in_var_TEXCOORD1.y)) + (texelFetch(uBonePalette, int(_124 + 2u)).xyz * in_var_TEXCOORD1.z)) + texelFetch(uBonePalette, int(_124 + 3u)).xyz) * (1.0 - in_var_TEXCOORD0.w));
    vec4 _155 = vec4(_151, 1.0);
    bool _158 = in_var_TEXCOORD3.w < 0.0;
    float _163;
    if (_158)
    {
        _163 = (-1.0) - in_var_TEXCOORD3.w;
    }
    else
    {
        _163 = in_var_TEXCOORD3.w;
    }
    uint _165 = uint(_163 + 0.5);
    float _174;
    if (_158)
    {
        _174 = in_var_TEXCOORD2.w;
    }
    else
    {
        _174 = in_var_TEXCOORD0.w;
    }
    uint _178 = (_165 & 255u) * 4u;
    uint _198 = ((_165 >> 8u) & 255u) * 4u;
    vec4 _235 = _155 * spvWorkaroundRowMajor(MikuPanUniforms.model);
    vec4 _237 = (_235 * spvWorkaroundRowMajor(MikuPanUniforms.view)) * spvWorkaroundRowMajor(MikuPanUniforms.projection);
    _237.z = 0.5 * (_237.z + _237.w);
    vec4 _251 = vec4(normalize(vec4((((((texelFetch(uBonePalette, int(_178)).xyz * in_var_TEXCOORD2.x) + (texelFetch(uBonePalette, int(_178 + 1u)).xyz * in_var_TEXCOORD2.y)) + (texelFetch(uBonePalette, int(_178 + 2u)).xyz * in_var_TEXCOORD2.z)) * _174) + ((((texelFetch(uBonePalette, int(_198)).xyz * in_var_TEXCOORD3.x) + (texelFetch(uBonePalette, int(_198 + 1u)).xyz * in_var_TEXCOORD3.y)) + (texelFetch(uBonePalette, int(_198 + 2u)).xyz * in_var_TEXCOORD3.z)) * (1.0 - in_var_TEXCOORD2.w))) * texelFetch(uBonePalette, int(_178 + 3u)).w, 1.0).xyz * spvWorkaroundRowMajor(MikuPanUniforms.normalMatrix)), 1.0);
    vec4 _254 = _155 * spvWorkaroundRowMajor(MikuPanUniforms.modelView);
    vec3 _400;
    if (MikuPanUniforms.uFlags0.w == 1)
    {
        vec3 _262 = normalize(_251.xyz);
        vec3 _267;
        _267 = LightBlock.uAmbient.xyz;
        for (int _270 = 0; _270 < LightBlock.uParCount.x; )
        {
            float _279 = dot(_262, LightBlock.uParDir[_270].xyz);
            float _284 = dot(_262, LightBlock.uParHalfway[_270].xyz);
            _267 = (_267 + (LightBlock.uParDiffuse[_270].xyz * (isnan(0.0) ? _279 : (isnan(_279) ? 0.0 : max(_279, 0.0))))) + (LightBlock.uParSpecular[_270].xyz * pow(isnan(0.0) ? _284 : (isnan(_284) ? 0.0 : max(_284, 0.0)), 4.0));
            _270++;
            continue;
        }
        vec3 _297;
        _297 = _267;
        vec3 _298;
        for (int _300 = 0; _300 < LightBlock.uPointCount.x; _297 = _298, _300++)
        {
            vec3 _311 = LightBlock.uPointPos[_300].xyz - _254.xyz;
            float _312 = dot(_311, _311);
            if (_312 <= 0.0)
            {
                _298 = _297;
                continue;
            }
            float _316 = inversesqrt(_312);
            float _318 = dot(_262, _311 * _316);
            float _323 = ((isnan(0.0) ? _318 : (isnan(_318) ? 0.0 : max(_318, 0.0))) * LightBlock.uPointPower[_300].x) * _316;
            float _324 = isnan(1.0) ? _323 : (isnan(_323) ? 1.0 : min(_323, 1.0));
            float _330 = _324 * _324;
            float _331 = _330 * _330;
            _298 = (_297 + (LightBlock.uPointDiffuse[_300].xyz * _324)) + (LightBlock.uPointSpecular[_300].xyz * (_331 * _331));
        }
        vec3 _339;
        _339 = _297;
        vec3 _340;
        for (int _342 = 0; _342 < LightBlock.uSpotCount.x; _339 = _340, _342++)
        {
            vec3 _353 = LightBlock.uSpotPos[_342].xyz - _254.xyz;
            float _354 = dot(_353, _353);
            if (_354 <= 0.0)
            {
                _340 = _339;
                continue;
            }
            float _358 = inversesqrt(_354);
            vec3 _359 = _353 * _358;
            float _364 = dot(_359, normalize(LightBlock.uSpotDir[_342].xyz));
            float _365 = isnan(0.0) ? _364 : (isnan(_364) ? 0.0 : max(_364, 0.0));
            float _366 = _365 * _365;
            float _369 = _366 - LightBlock.uSpotIntens[_342].x;
            float _374 = clamp((isnan(0.0) ? _369 : (isnan(_369) ? 0.0 : max(_369, 0.0))) * LightBlock.uSpotIntens[_342].y, 0.0, 1.0);
            if (_366 <= LightBlock.uSpotIntens[_342].x)
            {
                _340 = _339;
                continue;
            }
            float _378 = dot(_262, _359);
            float _383 = ((isnan(0.0) ? _378 : (isnan(_378) ? 0.0 : max(_378, 0.0))) * LightBlock.uSpotPower[_342].x) * _358;
            float _384 = isnan(1.0) ? _383 : (isnan(_383) ? 1.0 : min(_383, 1.0));
            float _391 = _384 * _384;
            float _392 = _391 * _391;
            _340 = (_339 + ((LightBlock.uSpotDiffuse[_342].xyz * _384) * _374)) + ((LightBlock.uSpotSpecular[_342].xyz * (_392 * _392)) * _374);
        }
        _400 = _339;
    }
    else
    {
        _400 = vec3(0.0);
    }
    gl_Position = _237;
    out_var_TEXCOORD0 = in_var_TEXCOORD4;
    out_var_TEXCOORD1 = _251;
    out_var_TEXCOORD2 = _254;
    out_var_TEXCOORD3 = _235;
    out_var_TEXCOORD4 = vec3(0.0);
    out_var_TEXCOORD5 = _400;
    gl_Position.z = 2.0 * gl_Position.z - gl_Position.w;
}


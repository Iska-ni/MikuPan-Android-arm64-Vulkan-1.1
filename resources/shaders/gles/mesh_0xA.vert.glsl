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
layout(location = 1) in vec4 in_var_TEXCOORD1;
layout(location = 2) in vec2 in_var_TEXCOORD2;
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
    vec4 _77 = in_var_TEXCOORD0 * spvWorkaroundRowMajor(MikuPanUniforms.view);
    vec4 _78 = _77 * spvWorkaroundRowMajor(MikuPanUniforms.projection);
    _78.z = 0.5 * (_78.z + _78.w);
    vec4 _97 = vec4(normalize(in_var_TEXCOORD1.xyz * mat3(spvWorkaroundRowMajor(MikuPanUniforms.view)[0].xyz, spvWorkaroundRowMajor(MikuPanUniforms.view)[1].xyz, spvWorkaroundRowMajor(MikuPanUniforms.view)[2].xyz)), 1.0);
    vec3 _243;
    if (MikuPanUniforms.uFlags0.w == 1)
    {
        vec3 _105 = normalize(_97.xyz);
        vec3 _110;
        _110 = LightBlock.uAmbient.xyz;
        for (int _113 = 0; _113 < LightBlock.uParCount.x; )
        {
            float _122 = dot(_105, LightBlock.uParDir[_113].xyz);
            float _127 = dot(_105, LightBlock.uParHalfway[_113].xyz);
            _110 = (_110 + (LightBlock.uParDiffuse[_113].xyz * (isnan(0.0) ? _122 : (isnan(_122) ? 0.0 : max(_122, 0.0))))) + (LightBlock.uParSpecular[_113].xyz * pow(isnan(0.0) ? _127 : (isnan(_127) ? 0.0 : max(_127, 0.0)), 4.0));
            _113++;
            continue;
        }
        vec3 _140;
        _140 = _110;
        vec3 _141;
        for (int _143 = 0; _143 < LightBlock.uPointCount.x; _140 = _141, _143++)
        {
            vec3 _154 = LightBlock.uPointPos[_143].xyz - _77.xyz;
            float _155 = dot(_154, _154);
            if (_155 <= 0.0)
            {
                _141 = _140;
                continue;
            }
            float _159 = inversesqrt(_155);
            float _161 = dot(_105, _154 * _159);
            float _166 = ((isnan(0.0) ? _161 : (isnan(_161) ? 0.0 : max(_161, 0.0))) * LightBlock.uPointPower[_143].x) * _159;
            float _167 = isnan(1.0) ? _166 : (isnan(_166) ? 1.0 : min(_166, 1.0));
            float _173 = _167 * _167;
            float _174 = _173 * _173;
            _141 = (_140 + (LightBlock.uPointDiffuse[_143].xyz * _167)) + (LightBlock.uPointSpecular[_143].xyz * (_174 * _174));
        }
        vec3 _182;
        _182 = _140;
        vec3 _183;
        for (int _185 = 0; _185 < LightBlock.uSpotCount.x; _182 = _183, _185++)
        {
            vec3 _196 = LightBlock.uSpotPos[_185].xyz - _77.xyz;
            float _197 = dot(_196, _196);
            if (_197 <= 0.0)
            {
                _183 = _182;
                continue;
            }
            float _201 = inversesqrt(_197);
            vec3 _202 = _196 * _201;
            float _207 = dot(_202, normalize(LightBlock.uSpotDir[_185].xyz));
            float _208 = isnan(0.0) ? _207 : (isnan(_207) ? 0.0 : max(_207, 0.0));
            float _209 = _208 * _208;
            float _212 = _209 - LightBlock.uSpotIntens[_185].x;
            float _217 = clamp((isnan(0.0) ? _212 : (isnan(_212) ? 0.0 : max(_212, 0.0))) * LightBlock.uSpotIntens[_185].y, 0.0, 1.0);
            if (_209 <= LightBlock.uSpotIntens[_185].x)
            {
                _183 = _182;
                continue;
            }
            float _221 = dot(_105, _202);
            float _226 = ((isnan(0.0) ? _221 : (isnan(_221) ? 0.0 : max(_221, 0.0))) * LightBlock.uSpotPower[_185].x) * _201;
            float _227 = isnan(1.0) ? _226 : (isnan(_226) ? 1.0 : min(_226, 1.0));
            float _234 = _227 * _227;
            float _235 = _234 * _234;
            _183 = (_182 + ((LightBlock.uSpotDiffuse[_185].xyz * _227) * _217)) + ((LightBlock.uSpotSpecular[_185].xyz * (_235 * _235)) * _217);
        }
        _243 = _182;
    }
    else
    {
        _243 = vec3(0.0);
    }
    gl_Position = _78;
    out_var_TEXCOORD0 = in_var_TEXCOORD2;
    out_var_TEXCOORD1 = _97;
    out_var_TEXCOORD2 = _77;
    out_var_TEXCOORD3 = in_var_TEXCOORD0;
    out_var_TEXCOORD4 = vec3(0.0);
    out_var_TEXCOORD5 = _243;
    gl_Position.z = 2.0 * gl_Position.z - gl_Position.w;
}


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

layout(location = 0) in highp vec4 in_var_TEXCOORD0;
layout(location = 1) in highp vec4 in_var_TEXCOORD1;
layout(location = 0) out highp vec4 out_var_SV_Target0;

void main()
{
    highp vec4 _339;
    do
    {
        highp float _86 = clamp(in_var_TEXCOORD1.w, 0.0, 1.0);
        if (_86 <= 0.0039215688593685626983642578125)
        {
            discard;
        }
        bool _96;
        if (MikuPanUniforms.uFlags2.w != 6)
        {
            _96 = MikuPanUniforms.uFlags2.w == 7;
        }
        else
        {
            _96 = true;
        }
        if (_96)
        {
            highp vec4 _182;
            do
            {
                highp vec2 _105 = MikuPanUniforms.uFramebufferUvScale.xy * vec2(0.0009765625, 0.00390625);
                highp vec4 _110 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(in_var_TEXCOORD0.xy, vec2(0.0), vec2(1.0)));
                highp vec4 _118 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(in_var_TEXCOORD0.xy + _105, vec2(0.0), vec2(1.0)));
                highp vec4 _126 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(in_var_TEXCOORD0.xy - _105, vec2(0.0), vec2(1.0)));
                highp vec2 _134 = vec2(_105.x, -_105.y);
                highp vec4 _138 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(in_var_TEXCOORD0.xy + _134, vec2(0.0), vec2(1.0)));
                highp vec4 _146 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(in_var_TEXCOORD0.xy - _134, vec2(0.0), vec2(1.0)));
                highp vec3 _149 = (((((_110.xyz * 4.0) + _118.xyz) + _126.xyz) + _138.xyz) + _146.xyz) * 0.125;
                if (MikuPanUniforms.uFlags2.w == 7)
                {
                    _182 = vec4(_149, _86);
                    break;
                }
                _182 = vec4(mix(texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(gl_FragCoord.xy / MikuPanUniforms.uRenderSize.xy, vec2(0.0), vec2(1.0))).xyz, clamp(_149 * pow(vec3(1.0) + clamp(mix(in_var_TEXCOORD0.zzw, in_var_TEXCOORD1.xyz, vec3(0.75)), vec3(0.0), vec3(1.0)), vec3(8.0)), vec3(0.0), vec3(1.0)), vec3(_86)), 1.0);
                break;
            } while(false);
            _339 = _182;
            break;
        }
        bool _284;
        highp vec2 _285;
        bool _286;
        highp vec2 _287;
        if (MikuPanUniforms.uFlags2.w == 1)
        {
            highp vec2 _198 = clamp(vec2(gl_FragCoord.x / MikuPanUniforms.uRenderSize.x, gl_FragCoord.y / MikuPanUniforms.uRenderSize.y), vec2(0.0), vec2(1.0));
            _284 = false;
            _285 = _198;
            _286 = false;
            _287 = _198;
        }
        else
        {
            bool _199 = MikuPanUniforms.uFlags2.w == 2;
            highp vec2 _281;
            bool _282;
            highp vec2 _283;
            if (_199)
            {
                _281 = clamp(vec2(gl_FragCoord.x / MikuPanUniforms.uRenderSize.x, gl_FragCoord.y / MikuPanUniforms.uRenderSize.y), vec2(0.0), vec2(1.0));
                _282 = false;
                _283 = clamp(in_var_TEXCOORD0.xy, vec2(0.0), vec2(1.0));
            }
            else
            {
                highp vec2 _278;
                bool _279;
                highp vec2 _280;
                if (MikuPanUniforms.uFlags2.w == 3)
                {
                    highp vec2 _233 = clamp(MikuPanUniforms.uFramebufferUvOffset.xy + (in_var_TEXCOORD0.xy * MikuPanUniforms.uFramebufferUvScale.xy), MikuPanUniforms.uFramebufferUvOffset.xy, MikuPanUniforms.uFramebufferContentUvMax.xy);
                    _278 = _233;
                    _279 = true;
                    _280 = _233;
                }
                else
                {
                    highp vec2 _275;
                    bool _276;
                    highp vec2 _277;
                    if (MikuPanUniforms.uFlags2.w == 4)
                    {
                        highp vec2 _249 = clamp(vec2(gl_FragCoord.x / MikuPanUniforms.uRenderSize.x, gl_FragCoord.y / MikuPanUniforms.uRenderSize.y), vec2(0.0), vec2(1.0));
                        _275 = _249;
                        _276 = true;
                        _277 = _249;
                    }
                    else
                    {
                        bool _250 = MikuPanUniforms.uFlags2.w == 5;
                        highp vec2 _273;
                        highp vec2 _274;
                        if (_250)
                        {
                            highp vec2 _255 = clamp(in_var_TEXCOORD0.xy, vec2(0.0), vec2(1.0));
                            _273 = _255;
                            _274 = _255;
                        }
                        else
                        {
                            _273 = clamp(MikuPanUniforms.uFramebufferUvOffset.xy + (in_var_TEXCOORD0.zw * MikuPanUniforms.uFramebufferUvScale.xy), MikuPanUniforms.uFramebufferUvOffset.xy, MikuPanUniforms.uFramebufferContentUvMax.xy);
                            _274 = clamp(MikuPanUniforms.uFramebufferUvOffset.xy + (in_var_TEXCOORD0.xy * MikuPanUniforms.uFramebufferUvScale.xy), MikuPanUniforms.uFramebufferUvOffset.xy, MikuPanUniforms.uFramebufferContentUvMax.xy);
                        }
                        _275 = _273;
                        _276 = _250;
                        _277 = _274;
                    }
                    _278 = _275;
                    _279 = _276;
                    _280 = _277;
                }
                _281 = _278;
                _282 = _279;
                _283 = _280;
            }
            _284 = _199;
            _285 = _281;
            _286 = _282;
            _287 = _283;
        }
        highp vec4 _291 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, _287);
        highp vec3 _292 = _291.xyz;
        highp vec3 _320;
        if (_286)
        {
            _320 = _292 * in_var_TEXCOORD1.xyz;
        }
        else
        {
            highp vec4 _301 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, _285);
            highp vec3 _302 = _301.xyz;
            highp float _307 = isnan(in_var_TEXCOORD1.y) ? in_var_TEXCOORD1.x : (isnan(in_var_TEXCOORD1.x) ? in_var_TEXCOORD1.y : max(in_var_TEXCOORD1.x, in_var_TEXCOORD1.y));
            highp vec3 _313 = mix(_302, _292, vec3(clamp(isnan(in_var_TEXCOORD1.z) ? _307 : (isnan(_307) ? in_var_TEXCOORD1.z : max(_307, in_var_TEXCOORD1.z)), 0.0, 1.0)));
            highp vec3 _319;
            if (_284)
            {
                _319 = mix(_302, _313, vec3(_86));
            }
            else
            {
                _319 = _313;
            }
            _320 = _319;
        }
        highp vec3 _333;
        if (MikuPanUniforms.uFlags2.x != 0)
        {
            _333 = vec3(((_320.x + _320.y) + _320.z) * 0.3333333432674407958984375);
        }
        else
        {
            _333 = _320;
        }
        _339 = vec4(_333, _284 ? 1.0 : _86);
        break;
    } while(false);
    out_var_SV_Target0 = _339;
}


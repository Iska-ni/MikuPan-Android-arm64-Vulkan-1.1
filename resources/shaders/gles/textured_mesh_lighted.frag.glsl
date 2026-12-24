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
uniform highp sampler2D SPIRV_Cross_CombineduAuxTextureuAuxTextureSampler;

layout(location = 0) in highp vec2 in_var_TEXCOORD0;
layout(location = 1) in highp vec4 in_var_TEXCOORD1;
layout(location = 2) in highp vec4 in_var_TEXCOORD2;
layout(location = 3) in highp vec4 in_var_TEXCOORD3;
layout(location = 4) in highp vec3 in_var_TEXCOORD4;
layout(location = 5) in highp vec3 in_var_TEXCOORD5;
layout(location = 0) out highp vec4 out_var_SV_Target0;

highp mat4 spvWorkaroundRowMajor(highp mat4 wrap) { return wrap; }
mediump mat4 spvWorkaroundRowMajorMP(mediump mat4 wrap) { return wrap; }

void main()
{
    highp vec4 _575;
    do
    {
        highp vec4 _125 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, in_var_TEXCOORD0);
        highp vec4 _139;
        if (MikuPanUniforms.uFlags3.x != 0)
        {
            highp vec3 _137 = vec3(((_125.x + _125.y) + _125.z) * 0.3333333432674407958984375);
            _139 = vec4(_137.x, _137.y, _137.z, _125.w);
        }
        else
        {
            _139 = _125;
        }
        highp float _144 = _139.w * clamp(LightBlock.uMaterialAlpha.x, 0.0, 1.0);
        highp vec4 _145 = _139;
        _145.w = _144;
        if (MikuPanUniforms.uFlags1.x == 2)
        {
            if (_144 <= 0.0039215688593685626983642578125)
            {
                discard;
            }
            _575 = vec4(texture(SPIRV_Cross_CombineduAuxTextureuAuxTextureSampler, clamp(gl_FragCoord.xy / mix(mix(max(MikuPanUniforms.uRenderSize.xy, vec2(1.0)), vec2(1.0), isnan(MikuPanUniforms.uRenderSize.xy)), MikuPanUniforms.uRenderSize.xy, isnan(vec2(1.0))), vec2(0.0), vec2(1.0))).xyz, 1.0);
            break;
        }
        if (MikuPanUniforms.uFlags1.y == 2)
        {
            if (_144 <= 0.0039215688593685626983642578125)
            {
                discard;
            }
            _575 = vec4(1.0);
            break;
        }
        if (MikuPanUniforms.uFlags0.x == 1)
        {
            _575 = in_var_TEXCOORD1;
            break;
        }
        if (_144 <= 0.0039215688593685626983642578125)
        {
            discard;
        }
        if (MikuPanUniforms.uFlags0.z == 1)
        {
            highp vec3 _229;
            do
            {
                highp float _194 = clamp(MikuPanUniforms.uParams1.w, 0.0, 2.0);
                highp vec3 _195 = clamp(in_var_TEXCOORD4, vec3(0.0), vec3(1.0));
                highp vec3 _203 = clamp(((clamp((clamp(_195, vec3(0.0), vec3(1.0)) - vec3(0.0040000001899898052215576171875)) * vec3(1.00401604175567626953125), vec3(0.0), vec3(1.0)) - vec3(0.2199999988079071044921875)) * 1.08000004291534423828125) + vec3(0.2199999988079071044921875), vec3(0.0), vec3(1.0));
                highp vec3 _204 = _203 - vec3(0.62000000476837158203125);
                highp vec3 _210 = clamp(mix(_203, vec3(0.62000000476837158203125) + (_204 * 0.87999999523162841796875), clamp(_204 * vec3(2.631578922271728515625), vec3(0.0), vec3(1.0))), vec3(0.0), vec3(1.0));
                if (_194 <= 1.0)
                {
                    _229 = clamp(mix(_195, _210, vec3(_194)), vec3(0.0), vec3(1.0));
                    break;
                }
                highp float _218 = clamp(_194 - 1.0, 0.0, 1.0);
                _229 = clamp(mix(_210, pow(mix(mix(max(_210, vec3(0.0)), vec3(0.0), isnan(_210)), _210, isnan(vec3(0.0))), vec3(1.0 + (0.449999988079071044921875 * _218))), (vec3(1.0) - smoothstep(vec3(0.100000001490116119384765625), vec3(0.550000011920928955078125), _210)) * _218), vec3(0.0), vec3(1.0));
                break;
            } while(false);
            _575 = vec4(_229, _144);
            break;
        }
        if (MikuPanUniforms.uFlags0.y == 1)
        {
            highp vec3 _279;
            do
            {
                highp float _244 = clamp(MikuPanUniforms.uParams1.w, 0.0, 2.0);
                highp vec3 _245 = clamp(_145.xyz, vec3(0.0), vec3(1.0));
                highp vec3 _253 = clamp(((clamp((clamp(_245, vec3(0.0), vec3(1.0)) - vec3(0.0040000001899898052215576171875)) * vec3(1.00401604175567626953125), vec3(0.0), vec3(1.0)) - vec3(0.2199999988079071044921875)) * 1.08000004291534423828125) + vec3(0.2199999988079071044921875), vec3(0.0), vec3(1.0));
                highp vec3 _254 = _253 - vec3(0.62000000476837158203125);
                highp vec3 _260 = clamp(mix(_253, vec3(0.62000000476837158203125) + (_254 * 0.87999999523162841796875), clamp(_254 * vec3(2.631578922271728515625), vec3(0.0), vec3(1.0))), vec3(0.0), vec3(1.0));
                if (_244 <= 1.0)
                {
                    _279 = clamp(mix(_245, _260, vec3(_244)), vec3(0.0), vec3(1.0));
                    break;
                }
                highp float _268 = clamp(_244 - 1.0, 0.0, 1.0);
                _279 = clamp(mix(_260, pow(mix(mix(max(_260, vec3(0.0)), vec3(0.0), isnan(_260)), _260, isnan(vec3(0.0))), vec3(1.0 + (0.449999988079071044921875 * _268))), (vec3(1.0) - smoothstep(vec3(0.100000001490116119384765625), vec3(0.550000011920928955078125), _260)) * _268), vec3(0.0), vec3(1.0));
                break;
            } while(false);
            _575 = vec4(_279.x, _279.y, _279.z, _145.w);
            break;
        }
        highp vec3 _427;
        if (MikuPanUniforms.uFlags0.w == 1)
        {
            _427 = in_var_TEXCOORD5;
        }
        else
        {
            highp vec3 _288 = normalize(in_var_TEXCOORD1.xyz);
            highp vec3 _294;
            _294 = in_var_TEXCOORD4 + LightBlock.uAmbient.xyz;
            for (int _297 = 0; _297 < LightBlock.uParCount.x; )
            {
                highp float _306 = dot(_288, LightBlock.uParDir[_297].xyz);
                highp float _311 = dot(_288, LightBlock.uParHalfway[_297].xyz);
                _294 = (_294 + (LightBlock.uParDiffuse[_297].xyz * (isnan(0.0) ? _306 : (isnan(_306) ? 0.0 : max(_306, 0.0))))) + (LightBlock.uParSpecular[_297].xyz * pow(isnan(0.0) ? _311 : (isnan(_311) ? 0.0 : max(_311, 0.0)), 4.0));
                _297++;
                continue;
            }
            highp vec3 _324;
            _324 = _294;
            highp vec3 _325;
            for (int _327 = 0; _327 < LightBlock.uPointCount.x; _324 = _325, _327++)
            {
                highp vec3 _338 = LightBlock.uPointPos[_327].xyz - in_var_TEXCOORD2.xyz;
                highp float _339 = dot(_338, _338);
                if (_339 <= 0.0)
                {
                    _325 = _324;
                    continue;
                }
                highp float _343 = inversesqrt(_339);
                highp float _345 = dot(_288, _338 * _343);
                highp float _350 = ((isnan(0.0) ? _345 : (isnan(_345) ? 0.0 : max(_345, 0.0))) * LightBlock.uPointPower[_327].x) * _343;
                highp float _351 = isnan(1.0) ? _350 : (isnan(_350) ? 1.0 : min(_350, 1.0));
                highp float _357 = _351 * _351;
                highp float _358 = _357 * _357;
                _325 = (_324 + (LightBlock.uPointDiffuse[_327].xyz * _351)) + (LightBlock.uPointSpecular[_327].xyz * (_358 * _358));
            }
            highp vec3 _366;
            _366 = _324;
            highp vec3 _367;
            for (int _369 = 0; _369 < LightBlock.uSpotCount.x; _366 = _367, _369++)
            {
                highp vec3 _380 = LightBlock.uSpotPos[_369].xyz - in_var_TEXCOORD2.xyz;
                highp float _381 = dot(_380, _380);
                if (_381 <= 0.0)
                {
                    _367 = _366;
                    continue;
                }
                highp float _385 = inversesqrt(_381);
                highp vec3 _386 = _380 * _385;
                highp float _391 = dot(_386, normalize(LightBlock.uSpotDir[_369].xyz));
                highp float _392 = isnan(0.0) ? _391 : (isnan(_391) ? 0.0 : max(_391, 0.0));
                highp float _393 = _392 * _392;
                highp float _396 = _393 - LightBlock.uSpotIntens[_369].x;
                highp float _401 = clamp((isnan(0.0) ? _396 : (isnan(_396) ? 0.0 : max(_396, 0.0))) * LightBlock.uSpotIntens[_369].y, 0.0, 1.0);
                if (_393 <= LightBlock.uSpotIntens[_369].x)
                {
                    _367 = _366;
                    continue;
                }
                highp float _405 = dot(_288, _386);
                highp float _410 = ((isnan(0.0) ? _405 : (isnan(_405) ? 0.0 : max(_405, 0.0))) * LightBlock.uSpotPower[_369].x) * _385;
                highp float _411 = isnan(1.0) ? _410 : (isnan(_410) ? 1.0 : min(_410, 1.0));
                highp float _418 = _411 * _411;
                highp float _419 = _418 * _418;
                _367 = (_366 + ((LightBlock.uSpotDiffuse[_369].xyz * _411) * _401)) + ((LightBlock.uSpotSpecular[_369].xyz * (_419 * _419)) * _401);
            }
            _427 = _366;
        }
        highp vec3 _441;
        if (MikuPanUniforms.uFlags2.x != 0)
        {
            _441 = vec3(((_427.x + _427.y) + _427.z) * 0.3333333432674407958984375);
        }
        else
        {
            _441 = _427;
        }
        highp vec3 _446 = clamp((clamp(_441, vec3(0.0), vec3(1.0)) * _145.xyz) * 1.9921875, vec3(0.0), vec3(1.0));
        highp vec4 _472;
        if (MikuPanUniforms.uFlags1.x == 0)
        {
            highp vec3 _470 = mix(MikuPanUniforms.uFogColor.xyz, _446.xyz, vec3(clamp((MikuPanUniforms.uFog.w * ((-1.0) / in_var_TEXCOORD2.z)) + MikuPanUniforms.uFog.z, MikuPanUniforms.uFog.x, MikuPanUniforms.uFog.y)));
            _472 = vec4(_470.x, _470.y, _470.z, _145.w);
        }
        else
        {
            _472 = vec4(_446.x, _446.y, _446.z, _145.w);
        }
        highp vec4 _532;
        if (MikuPanUniforms.uFlags1.y == 1)
        {
            highp vec4 _478 = in_var_TEXCOORD3 * spvWorkaroundRowMajor(MikuPanUniforms.uShadowMatrix);
            highp float _479 = _478.w;
            highp vec4 _531;
            if (_479 > 0.0)
            {
                highp vec3 _485 = _478.xyz / vec3(_479);
                highp float _488 = (_485.x * 0.5) + 0.5;
                highp float _491 = 0.5 - (_485.y * 0.5);
                bool _497;
                if (_488 >= 0.0)
                {
                    _497 = _488 <= 1.0;
                }
                else
                {
                    _497 = false;
                }
                bool _501;
                if (_497)
                {
                    _501 = _491 >= 0.0;
                }
                else
                {
                    _501 = false;
                }
                bool _505;
                if (_501)
                {
                    _505 = _491 <= 1.0;
                }
                else
                {
                    _505 = false;
                }
                bool _510;
                if (_505)
                {
                    _510 = _485.z >= (-1.0);
                }
                else
                {
                    _510 = false;
                }
                bool _515;
                if (_510)
                {
                    _515 = _485.z <= 1.0;
                }
                else
                {
                    _515 = false;
                }
                highp vec4 _530;
                if (_515)
                {
                    highp vec3 _528 = _472.xyz * (1.0 - (texture(SPIRV_Cross_CombineduAuxTextureuAuxTextureSampler, vec2(_488, _491)).x * MikuPanUniforms.uParams0.y));
                    _530 = vec4(_528.x, _528.y, _528.z, _472.w);
                }
                else
                {
                    _530 = _472;
                }
                _531 = _530;
            }
            else
            {
                _531 = _472;
            }
            _532 = _531;
        }
        else
        {
            _532 = _472;
        }
        highp vec3 _573;
        do
        {
            highp float _538 = clamp(MikuPanUniforms.uParams1.w, 0.0, 2.0);
            highp vec3 _539 = clamp(_532.xyz, vec3(0.0), vec3(1.0));
            highp vec3 _547 = clamp(((clamp((clamp(_539, vec3(0.0), vec3(1.0)) - vec3(0.0040000001899898052215576171875)) * vec3(1.00401604175567626953125), vec3(0.0), vec3(1.0)) - vec3(0.2199999988079071044921875)) * 1.08000004291534423828125) + vec3(0.2199999988079071044921875), vec3(0.0), vec3(1.0));
            highp vec3 _548 = _547 - vec3(0.62000000476837158203125);
            highp vec3 _554 = clamp(mix(_547, vec3(0.62000000476837158203125) + (_548 * 0.87999999523162841796875), clamp(_548 * vec3(2.631578922271728515625), vec3(0.0), vec3(1.0))), vec3(0.0), vec3(1.0));
            if (_538 <= 1.0)
            {
                _573 = clamp(mix(_539, _554, vec3(_538)), vec3(0.0), vec3(1.0));
                break;
            }
            highp float _562 = clamp(_538 - 1.0, 0.0, 1.0);
            _573 = clamp(mix(_554, pow(mix(mix(max(_554, vec3(0.0)), vec3(0.0), isnan(_554)), _554, isnan(vec3(0.0))), vec3(1.0 + (0.449999988079071044921875 * _562))), (vec3(1.0) - smoothstep(vec3(0.100000001490116119384765625), vec3(0.550000011920928955078125), _554)) * _562), vec3(0.0), vec3(1.0));
            break;
        } while(false);
        _575 = vec4(_573.x, _573.y, _573.z, _532.w);
        break;
    } while(false);
    out_var_SV_Target0 = _575;
}


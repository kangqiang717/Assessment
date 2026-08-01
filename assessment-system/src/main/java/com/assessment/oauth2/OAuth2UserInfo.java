package com.assessment.oauth2;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import lombok.Data;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Data
@JsonIgnoreProperties(ignoreUnknown = true)
public class OAuth2UserInfo {

    private String id;
    private String name;
    private String loginName;
    private String mobile;
    private String orgCode;
    private String orgName;
    private String regionCode;
    private String regionName;
    private List<Map<String, Object>> roles = new ArrayList<>();
}

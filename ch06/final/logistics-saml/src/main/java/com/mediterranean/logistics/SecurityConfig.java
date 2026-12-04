package com.mediterranean.logistics;

import java.util.List;

import org.opensaml.core.xml.schema.XSString;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.ProviderManager;

import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.saml2.provider.service.authentication.OpenSaml5AuthenticationProvider;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        OpenSaml5AuthenticationProvider provider = new OpenSaml5AuthenticationProvider();

        OpenSaml5AuthenticationProvider.ResponseAuthenticationConverter converter =
            new OpenSaml5AuthenticationProvider.ResponseAuthenticationConverter();
        converter.setGrantedAuthoritiesConverter(assertion -> {
            List<GrantedAuthority> authorities = assertion.getAttributeStatements().stream()
                .flatMap(stmt -> stmt.getAttributes().stream())
                .filter(attr -> "Role".equals(attr.getName()))
                .flatMap(attr -> attr.getAttributeValues().stream())
                .map(val -> (GrantedAuthority) new SimpleGrantedAuthority(((XSString) val).getValue()))
                .toList();
            return authorities;
        });
        provider.setResponseAuthenticationConverter(converter);

        http
            .authorizeHttpRequests(authorize -> authorize
                .requestMatchers("/routes", "/partners")
                    .hasAuthority("cost-analyst")
                .anyRequest().authenticated()
            )
            .saml2Login(saml -> saml
                .authenticationManager(new ProviderManager(provider))
            )
            .logout(logout -> logout
                .logoutSuccessUrl("/")
            );
        return http.build();
    }
}

package com.sports.security;

import com.sports.modules.match.controller.SportMatchController;
import com.sports.modules.match.service.MatchPlanningService;
import com.sports.modules.match.service.SportMatchService;
import com.sports.modules.event.service.EventAccess;
import com.sports.modules.sportitem.service.ProjectCoachAccess;
import com.sports.modules.system.controller.UserController;
import com.sports.modules.system.dto.UserDTO;
import com.sports.modules.system.dto.UserQueryDTO;
import com.sports.modules.system.service.SysUserService;
import com.sports.security.domain.LoginUser;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.context.annotation.AnnotationConfigApplicationContext;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.core.context.SecurityContextHolder;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class StaffWorkspaceAuthorizationTest {
    @Configuration @EnableMethodSecurity static class SecurityConfig {}
    private AnnotationConfigApplicationContext context;
    private SportMatchService matches;
    private SysUserService users;

    @BeforeEach void setup() {
        matches = mock(SportMatchService.class);
        users = mock(SysUserService.class);
        context = new AnnotationConfigApplicationContext();
        context.register(SecurityConfig.class);
        context.registerBean(UserController.class, () -> new UserController(users));
        context.registerBean(SportMatchController.class, () -> new SportMatchController(matches,
                mock(MatchPlanningService.class), mock(EventAccess.class), mock(ProjectCoachAccess.class), mock(JdbcTemplate.class)));
        context.refresh();
    }
    @AfterEach void teardown() { SecurityContextHolder.clearContext(); context.close(); }
    private void login(String role) {
        var user = new LoginUser(); user.setUserId(1L); user.setRole(role); user.setStatus(1);
        SecurityContextHolder.getContext().setAuthentication(new UsernamePasswordAuthenticationToken(user, null, user.getAuthorities()));
    }
    @ParameterizedTest @ValueSource(strings = {"ADMIN", "EVENT_ADMIN", "TEACHER"})
    void staffCanReadTheSameUserAndMatchWorkspace(String role) {
        login(role);
        var query = new UserQueryDTO();
        context.getBean(UserController.class).pageUsers(query);
        context.getBean(SportMatchController.class).pageMatches(1, 10, null, null, null, null, null);
        verify(users).pageUsers(query);
        verify(matches).pageMatches(1, 10, null, null, null, null, null);
    }
    @ParameterizedTest @ValueSource(strings = {"EVENT_ADMIN", "TEACHER", "STUDENT"})
    void viewingUserManagementDoesNotGrantAccountMutation(String role) {
        login(role);
        assertThrows(AccessDeniedException.class, () -> context.getBean(UserController.class).createUser(new UserDTO()));
        verifyNoInteractions(users);
    }
    @ParameterizedTest @ValueSource(strings = {"ADMIN", "EVENT_ADMIN", "STUDENT"})
    void onlyProjectRefereeRoleMayReachMatchImporter(String role) {
        login(role);
        assertThrows(AccessDeniedException.class, () -> context.getBean(SportMatchController.class).importMatches(
                1L, new MockMultipartFile("file", new byte[0])));
        verifyNoInteractions(matches);
    }
    @Test void studentsCannotReadStaffWorkspace() {
        login("STUDENT");
        assertThrows(AccessDeniedException.class, () -> context.getBean(UserController.class).pageUsers(new UserQueryDTO()));
        assertThrows(AccessDeniedException.class, () -> context.getBean(SportMatchController.class)
                .pageMatches(1, 10, null, null, null, null, null));
    }
}

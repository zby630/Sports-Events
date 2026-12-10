package com.sports.modules.match;

import com.alibaba.excel.EasyExcel;
import com.sports.common.exception.BusinessException;
import com.sports.modules.match.dto.MatchRosterRow;
import com.sports.modules.match.service.MatchRosterImport;
import com.sports.modules.sportitem.service.ProjectCoachAccess.Participant;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;

import java.io.ByteArrayOutputStream;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class MatchRosterImportTest {
    private final List<Participant> eligible = List.of(
            new Participant(1L, "林晨", "2025010101", null),
            new Participant(2L, "陈雨", "2025010102", null),
            new Participant(3L, "周浩", "2025020101", null),
            new Participant(4L, "李悦", "2025020102", null));

    @Test void excelRoundTripPreservesImportedOrderAndStudentNumbers() {
        var rows = List.of(row("2025020102", "李悦"), row("2025010101", "林晨"),
                row("2025020101", "周浩"), row("2025010102", "陈雨"));
        var output = new ByteArrayOutputStream();
        EasyExcel.write(output, MatchRosterRow.class).sheet("名单").doWrite(rows);
        var file = new MockMultipartFile("file", "名单.xlsx", "application/octet-stream", output.toByteArray());
        assertEquals(List.of(4L, 1L, 3L, 2L), MatchRosterImport.parse(file, eligible));
    }

    @Test void rejectsDuplicateStudentsEvenWhenRowCountMatches() {
        var ex = assertThrows(BusinessException.class, () -> MatchRosterImport.validate(List.of(
                row("2025010101", ""), row("2025010101", ""), row("2025020101", ""), row("2025020102", "")), eligible));
        assertTrue(ex.getMessage().contains("第3行：重复学号"));
    }

    @Test void rejectsUnapprovedOrOtherProjectEntrants() {
        var ex = assertThrows(BusinessException.class, () -> MatchRosterImport.validate(List.of(
                row("2025010101", ""), row("9999", "")), eligible));
        assertTrue(ex.getMessage().contains("不在本轮已审核或晋级名单"));
    }

    @Test void rejectsIncompleteRosterToPreventSilentlyDroppingEntrants() {
        var ex = assertThrows(BusinessException.class, () -> MatchRosterImport.validate(List.of(
                row("2025010101", ""), row("2025010102", "")), eligible));
        assertTrue(ex.getMessage().contains("完整名单"));
    }

    @Test void rejectsMismatchedName() {
        assertTrue(assertThrows(BusinessException.class, () -> MatchRosterImport.validate(List.of(
                row("2025010101", "陈雨"), row("2025010102", "")), eligible.subList(0, 2))).getMessage().contains("姓名"));
    }

    @Test void teamsAreMatchedByCaptainAndTeamName() {
        var teams = List.of(new Participant(11L, "林晨", "2025010101", "计算机学院一队"),
                new Participant(12L, "周浩", "2025020101", "机械学院一队"));
        var first = row("2025020101", "周浩"); first.setTeamName("机械学院一队");
        var second = row("2025010101", "林晨"); second.setTeamName("计算机学院一队");
        assertEquals(List.of(12L, 11L), MatchRosterImport.validate(List.of(first, second), teams));
        first.setTeamName("另一支队伍");
        assertTrue(assertThrows(BusinessException.class, () -> MatchRosterImport.validate(List.of(first, second), teams))
                .getMessage().contains("队名"));
    }

    @Test void rejectsOddCount() {
        assertTrue(assertThrows(BusinessException.class, () -> MatchRosterImport.validate(List.of(
                row("2025010101", ""), row("2025010102", ""), row("2025020101", "")), eligible))
                .getMessage().contains("偶数"));
    }

    @Test void rejectsEmptyOrNonExcelFiles() {
        assertThrows(BusinessException.class, () -> MatchRosterImport.parse(
                new MockMultipartFile("file", "名单.csv", "text/csv", "学号".getBytes()), eligible));
        assertThrows(BusinessException.class, () -> MatchRosterImport.parse(
                new MockMultipartFile("file", "名单.xlsx", "application/octet-stream", new byte[0]), eligible));
    }

    @Test void rejectsWrongHeaderAndCorruptWorkbooks() {
        var output = new ByteArrayOutputStream();
        EasyExcel.write(output).head(List.of(List.of("编号"))).sheet().doWrite(List.of(List.of("2025010101")));
        var ex = assertThrows(BusinessException.class, () -> MatchRosterImport.parse(new MockMultipartFile(
                "file", "名单.xlsx", "application/octet-stream", output.toByteArray()), eligible));
        assertTrue(ex.getMessage().contains("表头"));
        assertThrows(BusinessException.class, () -> MatchRosterImport.parse(new MockMultipartFile(
                "file", "名单.xlsx", "application/octet-stream", new byte[]{1, 2, 3}), eligible));
    }

    private MatchRosterRow row(String number, String name) {
        var row = new MatchRosterRow(); row.setStudentNo(number); row.setName(name); return row;
    }
}

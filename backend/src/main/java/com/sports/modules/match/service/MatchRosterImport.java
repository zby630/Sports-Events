package com.sports.modules.match.service;

import com.alibaba.excel.EasyExcel;
import com.alibaba.excel.context.AnalysisContext;
import com.alibaba.excel.event.AnalysisEventListener;
import com.sports.common.exception.BusinessException;
import com.sports.modules.match.dto.MatchRosterRow;
import com.sports.modules.sportitem.service.ProjectCoachAccess.Participant;
import org.springframework.web.multipart.MultipartFile;

import java.util.*;

/** Validates the complete round roster before any match is written. */
public final class MatchRosterImport {
    private MatchRosterImport() {}
    public static final int MAX_ENTRIES = 512;

    public static List<Long> parse(MultipartFile file, List<Participant> eligible) {
        String filename = file.getOriginalFilename();
        if (file.isEmpty() || file.getSize() > 5 * 1024 * 1024 || filename == null
                || !filename.toLowerCase(Locale.ROOT).matches(".*\\.xlsx?")) {
            throw new BusinessException("请选择不超过5MB的xlsx或xls名单文件");
        }
        List<MatchRosterRow> rows = new ArrayList<>();
        try (var input = file.getInputStream()) {
            EasyExcel.read(input, MatchRosterRow.class, new AnalysisEventListener<MatchRosterRow>() {
                @Override public void invokeHeadMap(Map<Integer, String> head, AnalysisContext context) {
                    if (!"学号".equals(head.get(0))) throw new BusinessException("第一列表头须为「学号」，请使用名单模板");
                }
                @Override public void invoke(MatchRosterRow row, AnalysisContext context) {
                    if (rows.size() >= MAX_ENTRIES) throw new BusinessException("每轮最多导入512名参赛者或队伍");
                    rows.add(row);
                }
                @Override public void doAfterAllAnalysed(AnalysisContext context) {}
            }).sheet().doRead();
        } catch (BusinessException ex) { throw ex;
        } catch (Exception ex) {
            Throwable cause = ex;
            while (cause.getCause() != null && cause != cause.getCause()) {
                cause = cause.getCause();
                if (cause instanceof BusinessException business) throw business;
            }
            throw new BusinessException("无法读取名单，请使用Excel模板并将学号设为文本");
        }
        return validate(rows, eligible);
    }

    public static List<Long> validate(List<MatchRosterRow> rows, List<Participant> eligible) {
        if (rows.size() < 2 || rows.size() % 2 != 0 || rows.size() > MAX_ENTRIES)
            throw new BusinessException("每轮需2至512名参赛者（团队项目为队伍），且数量为偶数；请先处理轮空名额");
        Map<String, Participant> byNumber = new HashMap<>();
        for (Participant person : eligible) {
            String number = clean(person.studentNo());
            if (number.isEmpty() || byNumber.put(number, person) != null)
                throw new BusinessException("参赛名单存在空白或重复学号，请先完善账号学号");
        }
        List<Long> ids = new ArrayList<>();
        Set<String> seen = new HashSet<>();
        List<String> errors = new ArrayList<>();
        for (int i = 0; i < rows.size(); i++) {
            MatchRosterRow row = rows.get(i);
            String number = clean(row.getStudentNo());
            String prefix = "第" + (i + 2) + "行：";
            Participant person = byNumber.get(number);
            if (number.isEmpty()) errors.add(prefix + "学号不能为空");
            else if (!seen.add(number)) errors.add(prefix + "重复学号" + number);
            else if (person == null) errors.add(prefix + number + "不在本轮已审核或晋级名单中（团队请填队长学号）");
            else if (!clean(row.getName()).isEmpty() && !clean(row.getName()).equals(clean(person.realName())))
                errors.add(prefix + "姓名与学号不匹配");
            else if (!clean(row.getTeamName()).isEmpty() && !clean(row.getTeamName()).equals(clean(person.teamName())))
                errors.add(prefix + "队名与报名不匹配");
            else ids.add(person.userId());
        }
        if (!errors.isEmpty()) throw new BusinessException(String.join("；", errors.stream().limit(12).toList()));
        if (ids.size() != eligible.size())
            throw new BusinessException("请导入本轮完整名单，应有" + eligible.size() + "名参赛者或队伍，当前" + ids.size() + "名");
        return ids;
    }

    private static String clean(String value) { return value == null ? "" : value.trim(); }
}

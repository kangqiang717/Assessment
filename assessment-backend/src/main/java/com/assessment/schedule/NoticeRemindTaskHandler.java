package com.assessment.schedule;

import org.springframework.stereotype.Component;

@Component
public class NoticeRemindTaskHandler implements ScheduledTaskHandler {

    @Override
    public String taskCode() {
        return "NOTICE_REMIND";
    }

    @Override
    public String execute() {
        return "通知待办提醒任务已执行（预留扩展）";
    }
}

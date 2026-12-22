package com.example.thiruvizha;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/** Plain Java model objects plus JSON serialisation for the planner. */
final class PlannerData {
    private PlannerData() { }

    static String newId() {
        return UUID.randomUUID().toString().substring(0, 8);
    }

    static final class Member {
        String id;
        String name;

        Member() { }

        Member(String id, String name) {
            this.id = id;
            this.name = name;
        }
    }

    static final class Task {
        String id;
        String title;
        String category;
        String assignedTo;
        String due;
        boolean done;

        Task() { }

        Task(String id, String title, String category, String assignedTo, String due, boolean done) {
            this.id = id;
            this.title = title;
            this.category = category;
            this.assignedTo = assignedTo;
            this.due = due;
            this.done = done;
        }
    }

    static final class Guest {
        String id;
        String name;
        String group;
        String status;

        Guest() { }

        Guest(String id, String name, String group, String status) {
            this.id = id;
            this.name = name;
            this.group = group;
            this.status = status;
        }
    }

    static final class Expense {
        String id;
        String title;
        int amount;
        String category;
        String paidBy;

        Expense() { }

        Expense(String id, String title, int amount, String category, String paidBy) {
            this.id = id;
            this.title = title;
            this.amount = amount;
            this.category = category;
            this.paidBy = paidBy;
        }
    }

    static final class Event {
        String id;
        String name;
        String type;
        String date;
        int budget;
        List<Member> members = new ArrayList<>();
        List<Task> tasks = new ArrayList<>();
        List<Guest> guests = new ArrayList<>();
        List<Expense> expenses = new ArrayList<>();

        Member findMember(String id) {
            for (Member member : members) {
                if (member.id.equals(id)) return member;
            }
            return null;
        }

        String memberName(String id) {
            Member member = findMember(id);
            return member == null ? "Unassigned" : member.name;
        }
    }

    static final class AppData {
        List<Event> events = new ArrayList<>();
        String activeId;
    }

    /* ---------------- JSON ---------------- */

    private static String str(JSONObject object, String key) {
        try {
            return object.has(key) && !object.isNull(key) ? object.getString(key) : "";
        } catch (JSONException e) {
            return "";
        }
    }

    private static int integer(JSONObject object, String key) {
        try {
            return object.optInt(key, 0);
        } catch (Exception e) {
            return 0;
        }
    }

    private static boolean bool(JSONObject object, String key) {
        return object.optBoolean(key, false);
    }

    static String toJson(AppData data) throws JSONException {
        JSONObject root = new JSONObject();
        root.put("activeId", data.activeId == null ? "" : data.activeId);
        JSONArray eventsArray = new JSONArray();
        for (Event event : data.events) {
            JSONObject e = new JSONObject();
            e.put("id", event.id);
            e.put("name", event.name);
            e.put("type", event.type);
            e.put("date", event.date);
            e.put("budget", event.budget);

            JSONArray members = new JSONArray();
            for (Member member : event.members) {
                JSONObject m = new JSONObject();
                m.put("id", member.id);
                m.put("name", member.name);
                members.put(m);
            }
            e.put("members", members);

            JSONArray tasks = new JSONArray();
            for (Task task : event.tasks) {
                JSONObject t = new JSONObject();
                t.put("id", task.id);
                t.put("title", task.title);
                t.put("category", task.category);
                t.put("assignedTo", task.assignedTo);
                t.put("due", task.due);
                t.put("done", task.done);
                tasks.put(t);
            }
            e.put("tasks", tasks);

            JSONArray guests = new JSONArray();
            for (Guest guest : event.guests) {
                JSONObject g = new JSONObject();
                g.put("id", guest.id);
                g.put("name", guest.name);
                g.put("group", guest.group);
                g.put("status", guest.status);
                guests.put(g);
            }
            e.put("guests", guests);

            JSONArray expenses = new JSONArray();
            for (Expense expense : event.expenses) {
                JSONObject x = new JSONObject();
                x.put("id", expense.id);
                x.put("title", expense.title);
                x.put("amount", expense.amount);
                x.put("category", expense.category);
                x.put("paidBy", expense.paidBy);
                expenses.put(x);
            }
            e.put("expenses", expenses);
            eventsArray.put(e);
        }
        root.put("events", eventsArray);
        return root.toString();
    }

    static AppData fromJson(String json) throws JSONException {
        JSONObject root = new JSONObject(json);
        AppData data = new AppData();
        data.activeId = str(root, "activeId");
        JSONArray eventsArray = root.optJSONArray("events");
        if (eventsArray == null) return data;

        for (int i = 0; i < eventsArray.length(); i++) {
            JSONObject o = eventsArray.getJSONObject(i);
            Event event = new Event();
            event.id = str(o, "id");
            event.name = str(o, "name");
            event.type = str(o, "type");
            event.date = str(o, "date");
            event.budget = integer(o, "budget");
            if (event.name.isEmpty()) event.name = "Untitled celebration";

            JSONArray members = o.optJSONArray("members");
            if (members != null) {
                for (int j = 0; j < members.length(); j++) {
                    JSONObject m = members.getJSONObject(j);
                    event.members.add(new Member(str(m, "id"), str(m, "name")));
                }
            }
            JSONArray tasks = o.optJSONArray("tasks");
            if (tasks != null) {
                for (int j = 0; j < tasks.length(); j++) {
                    JSONObject t = tasks.getJSONObject(j);
                    event.tasks.add(new Task(str(t, "id"), str(t, "title"), str(t, "category"),
                            str(t, "assignedTo"), str(t, "due"), bool(t, "done")));
                }
            }
            JSONArray guests = o.optJSONArray("guests");
            if (guests != null) {
                for (int j = 0; j < guests.length(); j++) {
                    JSONObject g = guests.getJSONObject(j);
                    event.guests.add(new Guest(str(g, "id"), str(g, "name"), str(g, "group"), str(g, "status")));
                }
            }
            JSONArray expenses = o.optJSONArray("expenses");
            if (expenses != null) {
                for (int j = 0; j < expenses.length(); j++) {
                    JSONObject x = expenses.getJSONObject(j);
                    event.expenses.add(new Expense(str(x, "id"), str(x, "title"), integer(x, "amount"),
                            str(x, "category"), str(x, "paidBy")));
                }
            }
            data.events.add(event);
        }
        return data;
    }

    /* ---------------- First-run sample data ---------------- */

    static AppData seed() {
        AppData data = new AppData();

        Event pongal = new Event();
        pongal.id = "sample-pongal";
        pongal.name = "Pongal Celebration";
        pongal.type = "Pongal";
        pongal.date = "2027-01-14";
        pongal.budget = 25000;
        pongal.members.add(new Member("pm1", "Anjali"));
        pongal.members.add(new Member("pm2", "Rahul"));
        pongal.members.add(new Member("pm3", "Meera"));
        pongal.members.add(new Member("pm4", "Grandma"));
        pongal.tasks.add(new Task("pt1", "Deep clean the living room and pooja corner", "cleaning", "pm1", "2027-01-10", true));
        pongal.tasks.add(new Task("pt2", "Wash and iron festive clothes", "cleaning", "pm4", "2027-01-12", false));
        pongal.tasks.add(new Task("pt3", "Buy rice, dal, jaggery and ghee", "shopping", "pm2", "2027-01-11", true));
        pongal.tasks.add(new Task("pt4", "Pick up fresh sugarcane", "shopping", "pm2", "2027-01-13", false));
        pongal.tasks.add(new Task("pt5", "Draw kolam at the entrance", "decorations", "pm3", "2027-01-14", false));
        pongal.tasks.add(new Task("pt6", "String marigold garlands", "decorations", "pm1", "2027-01-13", false));
        pongal.tasks.add(new Task("pt7", "Cook ven pongal and sweet pongal", "sweets", "pm4", "2027-01-14", false));
        pongal.tasks.add(new Task("pt8", "Arrange banana leaves and plantain", "sweets", "pm3", "2027-01-14", false));
        pongal.tasks.add(new Task("pt9", "Send invitations to relatives", "guests", "pm1", "2027-01-05", true));
        pongal.guests.add(new Guest("pg1", "Uncle Suresh & family", "Relatives", "Confirmed"));
        pongal.guests.add(new Guest("pg2", "Aunty Kavitha", "Relatives", "Confirmed"));
        pongal.guests.add(new Guest("pg3", "Priya and Arjun", "Friends", "Invited"));
        pongal.guests.add(new Guest("pg4", "Neighbours - 12th Street", "Neighbours", "Invited"));
        pongal.guests.add(new Guest("pg5", "Grandpa", "Family", "Confirmed"));
        pongal.guests.add(new Guest("pg6", "Nisha", "Friends", "Declined"));
        pongal.expenses.add(new Expense("pe1", "Rice, dal and jaggery", 3200, "Groceries", "pm2"));
        pongal.expenses.add(new Expense("pe2", "Marigold flowers and kolam powder", 1450, "Decorations", "pm3"));
        pongal.expenses.add(new Expense("pe3", "Ghee and nuts", 2800, "Groceries", "pm2"));
        pongal.expenses.add(new Expense("pe4", "New pooja lamp", 1200, "Decorations", "pm1"));

        Event wedding = new Event();
        wedding.id = "sample-wedding";
        wedding.name = "Sister's Wedding";
        wedding.type = "Wedding";
        wedding.date = "2027-05-16";
        wedding.budget = 90000;
        wedding.members.add(new Member("wm1", "Anjali"));
        wedding.members.add(new Member("wm2", "Rahul"));
        wedding.members.add(new Member("wm3", "Mom"));
        wedding.tasks.add(new Task("wt1", "Book the wedding hall", "shopping", "wm1", "2027-02-01", true));
        wedding.tasks.add(new Task("wt2", "Deep clean guest rooms", "cleaning", "wm3", "2027-05-10", false));
        wedding.tasks.add(new Task("wt3", "Order wedding invitations", "guests", "wm2", "2027-03-15", false));
        wedding.tasks.add(new Task("wt4", "Finalise sweet menu", "sweets", "wm3", "2027-04-20", false));
        wedding.tasks.add(new Task("wt5", "Decorate the reception stage", "decorations", "wm1", "2027-05-15", false));
        wedding.guests.add(new Guest("wg1", "Patel family", "Relatives", "Invited"));
        wedding.guests.add(new Guest("wg2", "College friends", "Friends", "Confirmed"));
        wedding.expenses.add(new Expense("we1", "Wedding hall advance", 25000, "Other", "wm1"));

        data.events.add(pongal);
        data.events.add(wedding);
        data.activeId = pongal.id;
        return data;
    }
}

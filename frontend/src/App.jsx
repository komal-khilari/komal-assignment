import React, { useCallback, useEffect, useMemo, useState } from "react";

const emptyForm = {
  id: null,
  full_name: "",
  job_title: "",
  country: "",
  salary: "",
  email: "",
  department: "",
  hire_date: ""
};

async function api(path, options = {}) {
  const res = await fetch(path, {
    headers: { "Content-Type": "application/json", Accept: "application/json" },
    ...options
  });
  if (!res.ok) {
    const text = await res.text();
    throw new Error(text || res.statusText);
  }
  if (res.status === 204) return null;
  return res.json();
}

export default function App() {
  const [employees, setEmployees] = useState([]);
  const [form, setForm] = useState(emptyForm);
  const [error, setError] = useState("");
  const [insights, setInsights] = useState(null);
  const [insightCountry, setInsightCountry] = useState("US");

  const load = useCallback(async () => {
    setError("");
    try {
      const data = await api("/api/v1/employees");
      setEmployees(data);
    } catch (e) {
      setError(String(e.message));
    }
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  const onChange = (field) => (e) => setForm((f) => ({ ...f, [field]: e.target.value }));

  const onSubmit = async (e) => {
    e.preventDefault();
    setError("");
    const payload = {
      employee: {
        full_name: form.full_name,
        job_title: form.job_title,
        country: form.country,
        salary: Number(form.salary),
        email: form.email,
        department: form.department || null,
        hire_date: form.hire_date || null
      }
    };
    try {
      if (form.id) {
        await api(`/api/v1/employees/${form.id}`, {
          method: "PUT",
          body: JSON.stringify(payload)
        });
      } else {
        await api("/api/v1/employees", { method: "POST", body: JSON.stringify(payload) });
      }
      setForm(emptyForm);
      await load();
    } catch (err) {
      setError(err.message);
    }
  };

  const onEdit = (emp) => {
    setForm({
      id: emp.id,
      full_name: emp.full_name,
      job_title: emp.job_title,
      country: emp.country,
      salary: String(emp.salary),
      email: emp.email,
      department: emp.department || "",
      hire_date: emp.hire_date ? emp.hire_date.slice(0, 10) : ""
    });
  };

  const onDelete = async (id) => {
    if (!window.confirm("Delete this employee?")) return;
    setError("");
    try {
      await api(`/api/v1/employees/${id}`, { method: "DELETE" });
      if (form.id === id) setForm(emptyForm);
      await load();
    } catch (err) {
      setError(err.message);
    }
  };

  const loadInsights = async () => {
    setError("");
    try {
      const q = new URLSearchParams({ country: insightCountry });
      const data = await api(`/api/v1/salary_insights?${q.toString()}`);
      setInsights(data);
    } catch (err) {
      setError(err.message);
    }
  };

  const titleRows = useMemo(() => {
    if (!insights?.detail_by_job_title) return [];
    return Object.entries(insights.detail_by_job_title).sort((a, b) => a[0].localeCompare(b[0]));
  }, [insights]);

  return (
    <div style={{ fontFamily: "system-ui", maxWidth: 1100, margin: "24px auto", padding: 16 }}>
      <h1 style={{ fontSize: 22 }}>Salary management (POC)</h1>
      <p style={{ color: "#444" }}>
        HR tool: manage employees (sample list capped at 500 for UI responsiveness) and inspect salary
        aggregates by country.
      </p>

      {error ? (
        <pre style={{ background: "#fee", padding: 12, overflow: "auto" }}>{error}</pre>
      ) : null}

      <section style={{ marginTop: 24 }}>
        <h2 style={{ fontSize: 16 }}>Salary insights</h2>
        <div style={{ display: "flex", gap: 8, alignItems: "center", flexWrap: "wrap" }}>
          <label>
            Country{" "}
            <input value={insightCountry} onChange={(e) => setInsightCountry(e.target.value)} />
          </label>
          <button type="button" onClick={loadInsights}>
            Load
          </button>
        </div>
        {insights ? (
          <div style={{ marginTop: 12 }}>
            <table cellPadding={6} style={{ borderCollapse: "collapse", border: "1px solid #ccc" }}>
              <tbody>
                <tr>
                  <td>Employees</td>
                  <td>{insights.employee_count}</td>
                </tr>
                <tr>
                  <td>Min / Max / Avg</td>
                  <td>
                    {insights.min_salary} / {insights.max_salary} / {insights.avg_salary?.toFixed?.(2)}
                  </td>
                </tr>
                <tr>
                  <td>Median</td>
                  <td>{insights.median_salary?.toFixed?.(2)}</td>
                </tr>
              </tbody>
            </table>
            <h3 style={{ fontSize: 14, marginTop: 16 }}>By job title (same country)</h3>
            <table cellPadding={6} style={{ borderCollapse: "collapse", border: "1px solid #ccc" }}>
              <thead>
                <tr style={{ background: "#f4f4f4" }}>
                  <th align="left">Job title</th>
                  <th align="right">Count</th>
                  <th align="right">Avg</th>
                  <th align="right">Min</th>
                  <th align="right">Max</th>
                </tr>
              </thead>
              <tbody>
                {titleRows.map(([title, row]) => (
                  <tr key={title}>
                    <td>{title}</td>
                    <td align="right">{row.count}</td>
                    <td align="right">{row.avg.toFixed(2)}</td>
                    <td align="right">{row.min}</td>
                    <td align="right">{row.max}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : null}
      </section>

      <section style={{ marginTop: 32 }}>
        <h2 style={{ fontSize: 16 }}>{form.id ? "Edit employee" : "Add employee"}</h2>
        <form onSubmit={onSubmit} style={{ display: "grid", gap: 8, maxWidth: 520 }}>
          <input placeholder="Full name" value={form.full_name} onChange={onChange("full_name")} required />
          <input placeholder="Job title" value={form.job_title} onChange={onChange("job_title")} required />
          <input placeholder="Country (e.g. US)" value={form.country} onChange={onChange("country")} required />
          <input placeholder="Salary" type="number" value={form.salary} onChange={onChange("salary")} required />
          <input placeholder="Email" type="email" value={form.email} onChange={onChange("email")} required />
          <input placeholder="Department (optional)" value={form.department} onChange={onChange("department")} />
          <input placeholder="Hire date (YYYY-MM-DD)" value={form.hire_date} onChange={onChange("hire_date")} />
          <div style={{ display: "flex", gap: 8 }}>
            <button type="submit">Save</button>
            {form.id ? (
              <button type="button" onClick={() => setForm(emptyForm)}>
                Cancel edit
              </button>
            ) : null}
          </div>
        </form>
      </section>

      <section style={{ marginTop: 32 }}>
        <h2 style={{ fontSize: 16 }}>Employees (first 500)</h2>
        <button type="button" onClick={load} style={{ marginBottom: 8 }}>
          Refresh
        </button>
        <div style={{ overflowX: "auto" }}>
          <table cellPadding={6} style={{ borderCollapse: "collapse", border: "1px solid #ccc", width: "100%" }}>
            <thead>
              <tr style={{ background: "#f4f4f4" }}>
                <th align="left">Name</th>
                <th align="left">Title</th>
                <th align="left">Country</th>
                <th align="right">Salary</th>
                <th align="left">Email</th>
                <th />
              </tr>
            </thead>
            <tbody>
              {employees.map((e) => (
                <tr key={e.id}>
                  <td>{e.full_name}</td>
                  <td>{e.job_title}</td>
                  <td>{e.country}</td>
                  <td align="right">{e.salary}</td>
                  <td>{e.email}</td>
                  <td>
                    <button type="button" onClick={() => onEdit(e)}>
                      Edit
                    </button>{" "}
                    <button type="button" onClick={() => onDelete(e.id)}>
                      Delete
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}

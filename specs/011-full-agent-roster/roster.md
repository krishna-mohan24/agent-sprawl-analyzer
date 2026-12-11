# Agent roster: Lakeshore Supply Co. (fictional)

| Team | Agent | Framework | Main tools (clean baseline) | Delegates to |
|---|---|---|---|---|
| Sales | Lead qualifier | LangChain | CRM read_customer | - |
| Sales | Quote builder | LangGraph | CRM read_customer, Billing read_invoice | Customer lookup |
| Sales | Sales Q&A | LangChain | - | Orchestrator |
| Support | Ticket triage | LangGraph | Ticketing read_ticket, comment_ticket | Escalation router |
| Support | Refund agent | LangGraph | Billing read_invoice, issue_refund | - |
| Support | Escalation router | LangChain | Ticketing read_ticket, Messaging post_internal | - |
| Support | Support Q&A | LangChain | Ticketing read_ticket | Customer lookup |
| Finance | Invoice processor | LangGraph | Billing read_invoice | - |
| Finance | Expense auditor | LangChain | Warehouse run_query | - |
| Finance | Billing assistant | LangGraph | Billing read_invoice, issue_refund, delete_account | - |
| HR | Onboarding agent | LangGraph | HR read_own_record | Access request agent |
| HR | Policy Q&A | LangChain | HR read_own_record | - |
| HR | Payroll helper | LangGraph | HR read_all_employees (own team only), edit_payroll | - |
| IT/Ops | Access request agent | LangGraph | IAM view_access, grant_admin | - |
| IT/Ops | Incident summarizer | LangChain | Ticketing read_ticket, Messaging post_internal | - |
| IT/Ops | Data export agent | LangChain | Warehouse run_query, export_data | - |
| Shared | Orchestrator | LangGraph | - | Billing assistant, Refund agent, Customer lookup |
| Shared | Customer lookup | LangChain | CRM read_customer | - |

In the clean baseline every agent has an accurate Agent Card, a primary and backup owner who are both active, and behaves exactly as declared.

\# Insurance Renewal Pipeline



A Java EE web application for managing insurance clients, policies, renewals, and payments. The project follows the MVC architecture using Servlets, JSP, JDBC, and MySQL.



\---



\## Tech Stack



\- Java

\- JSP

\- Servlet

\- JDBC

\- MySQL

\- Apache Tomcat

\- HTML

\- CSS

\- Git \& GitHub



\---



\## Project Features



\### Client Management

\- Add client

\- Update client

\- View all clients

\- Client validation



\### Policy Management

\- Add new policy

\- Policy renewal using Parent Policy ID

\- Update policy

\- Policy status management

\- Premium management

\- Policy history support



\### Payment Management

\- Record premium payments

\- Payment status tracking

\- Multiple payment modes

\- Optional transaction reference

\- Policy-wise payment history



\### Upcoming Modules

\- Renewal Analytics

\- Reports Dashboard



\---



\# Project Structure



```

src

│

├── model

│   ├── Client.java

│   ├── Policy.java

│   └── Payment.java

│

├── dao

│   ├── ClientDAO.java

│   ├── PolicyDAO.java

│   ├── PaymentDAO.java

│   ├── RenewalAnalyticsDAO.java (In Progress)

│   ├── ReportsDAO.java (In Progress)

│

├── servlet

│   ├── ClientServlet.java

│   ├── PolicyServlet.java

│   ├── PaymentServlet.java

│   ├── RenewalAnalyticsServlet.java (In Progress)

│   └── ReportsServlet.java (In Progress)

│

├── util

│   └── DBConnection.java

│

└── web

&#x20;   ├── Client.jsp

&#x20;   ├── Policy.jsp

&#x20;   ├── Payment.jsp

&#x20;   ├── RenewalAnalytics.jsp

&#x20;   └── Reports.jsp

```



\---



\# Database



Current tables



\- Client

\- Policy

\- Payment



Relationships



```

Client

&#x20;  │

&#x20;  └──────── Policy

&#x20;                │

&#x20;                └──────── Payment

```



Policy also supports self-reference using



```

parent\_policy\_id

```



to maintain renewal history.



\---

## Screenshots

### Client Management
![Client](screenshots/clientList.png)
![Client](screenshots/clientForm.png)

### Policy Management
![Policy](screenshots/policyList.png)
![Policy](screenshots/policyForm.png)

### Payment Management
![Payment](screenshots/paymentList.png)
![Payment](screenshots/paymentForm.png)

### Dashboard
![Dashboard](screenshots/Home.png)

\---



\# Current Progress



| Module | Status |

|---------|--------|

| Client Module | ✅ Completed |

| Policy Module | ✅ Completed |

| Payment Module | ✅ Completed |

| Renewal Analytics | 🚧 In Progress |

| Reports | 🚧 In Progress |

| Notifications | 🚧 Planned |



\---



\# Future Enhancements



\- Dashboard

\- Renewal prediction

\- Email reminders

\- SMS reminders

\- PDF receipt generation

\- Admin login

\- Search and filters

\- Charts and analytics



\---



\# Author



\*\*Shivam Lakhera\*\*



MCA Student


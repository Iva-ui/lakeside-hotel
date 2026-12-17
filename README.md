Lakeside Hotel

SQL code video : https://youtu.be/FgmLmVp7m_0

This MySQL database was designed to support a small hotel business. It manages information for customers, rooms and bookings – plus handling payments. Prior to allowing a room to be booked, my system automatically compares proposed dates with existing bookings to ensure that no two bookings conflict. If there is a conflict then the new booking will not be accepted.

Different room types (Single, Double and Suite) can be defined along with their cost per night. Customers can be added and the system identifies available rooms for specified dates. Conflicting bookings are recognised and payments are made ensuring that no duplicate payments are made for the same booking. A range of reports is provided including details of all bookings (number of nights and costs) together with statistics showing how many bookings were made for each customer. Bookings can be cancelled and refunds processed as part of the same operation – meaning that bookings are never cancelled without a corresponding refund. At the end, payment details and current customer account balances can be viewed.

To use this system you will need MySQL 5.7 or later (I used DBngin to host MySQL). Connect to MySQL using DBeaver – specifying localhost:3306 as the address, root as the user name (and no password). Then open the lakeside_hotel.sql file and use Option+X (Alt+X for Windows) to execute all of the SQL in this file. Each SQL statement opens a new tab displaying its results. Alternatively, individual SQL statements can be executed (using Cmd+Enter (Ctrl+Enter for Windows) – but these must be executed in order from the beginning of the file.

As mentioned above, the SQL can be executed multiple times. To re-initialise the database (starting with a clean slate), simply remove the ‘--’ from in front of the DROP DATABASE command at the beginning of the file. Within the project directory, the lakeside_hotel.sql file defines the database tables together with test data. The relationships between tables are illustrated in er_diagram.png. Details of why particular database structures were implemented, together with details of all SQL statements are given in the report.

Number of nights defines a customer’s stay. Costs are then calculated by multiplying this figure by the relevant room cost per night. As noted above, data is not stored for costs – rather they are computed as required. Cancelled bookings are not removed from the database – instead they are flagged as such to maintain full payment records. Refunds are entered as negative values. The sum of values for a particular booking provides details of the customer’s outstanding account balance.

Testing

Whilst executing the SQL, automated testing is performed. One customer (Nino) is followed through the processes of checking for available rooms (between 10th and 13th July 2027), making a booking for room 204, unsuccessfully attempting to re-book room 204 (as it is already booked), making a payment (of £285.00), cancelling a booking (and processing a refund of -£285.00) and finally verifying that the customer’s account balance is zero and that room 204 is once again available.

In addition, the database automatically validates data. For example, it does not allow rooms to be defined with zero or negative costs. It also does not permit check-out dates to be earlier than check-in dates. Further, attempts to book for non-existent customers and/or rooms are not allowed. Duplicate email addresses for customers are also prohibited. Negative values for payments are not permitted. Through these mechanisms, the database ensures that data remains valid regardless of how data is entered.

Student Details

Student Name: Iva Kviriashvili

Student ID: [GH1060255]

GitHub repository link: https://github.com/Iva-ui/lakeside-hotel/tree/main





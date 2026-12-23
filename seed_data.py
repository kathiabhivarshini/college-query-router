"""Temporary Lambda function that loads categories, keywords and answers
into the DynamoDB table 'QueryCategories'. All answers are DEMO data."""
import boto3

table = boto3.resource("dynamodb").Table("QueryCategories")

# category | keywords (comma separated) | answer
DATA = """
greeting|hi,hello,hey,good morning,good evening|Hello! Ask me about admissions, fees, courses or hostel.
courses|course,courses,branch,branches,program,programs,stream,degree,departments|We offer B.Tech in CSE, ECE, EEE, Mechanical and Civil.
eligibility|eligibility,eligible,minimum marks,minimum percentage,qualification,criteria,age limit,can i apply|B.Tech needs at least 60% in 12th with Maths, Physics and Chemistry.
how_to_apply|how to apply,how do i apply,application process,admission process,apply online,application form,register,registration|Register on the admission portal, fill in the form, upload documents and pay the fee.
deadline|deadline,last date,apply by,closing date,due date,last day|The last date to apply is 30 June.
documents|document,documents,certificate,certificates,upload,mark sheet,marksheet,id proof,transfer certificate|Upload 10th and 12th mark sheets, ID proof, photo and transfer certificate.
fees|fee,fees,tuition,fee structure,course fee,annual fee|Tuition is Rs. 1,00,000 per year.
application_fee|application fee,application fees,registration fee,form fee|The application fee is Rs. 1,000, payable online.
fee_payment|pay fee,pay fees,payment,installment,installments,emi,upi,last date to pay fees|Fees can be paid online by UPI, card or net banking.
refund|refund,money back,cancel admission,withdraw admission,fee refund|Refunds follow the college cancellation policy. Contact the accounts office.
scholarship|scholarship,scholarships,fee waiver,concession,financial aid|Merit scholarships are available for students scoring above 90%.
loan|loan,education loan,bank loan|The office can issue a bonafide letter and fee estimate for education loans.
entrance_exam|entrance,entrance exam,eamcet,eapcet,jee,rank|Admission is based on entrance rank and counselling.
counselling|counselling,counseling,seat allotment,allotment|Counselling dates are published on the admission portal.
management_quota|management quota,management seat,nri quota,direct admission|Contact the admission office about management and NRI seats.
lateral_entry|lateral entry,diploma,ecet|Diploma holders can apply for second-year lateral entry.
status|status,application status,track application,selected,merit list|Log in to the portal and open My Application.
correction|edit application,correction,wrong details,change details|Email the admission office with your application number and the correction.
login_help|password,forgot password,reset password,login,cannot log in,otp|Use Forgot Password on the portal. If the OTP does not arrive, contact support.
hostel|hostel,hostels,accommodation,mess,room,hostel fee,hostel fees|Separate hostels with mess are available for boys and girls.
transport|bus,buses,transport,bus route,bus fee|College buses cover major city routes.
placements|placement,placements,package,salary,recruiters,internship,jobs|The placement cell arranges training, internships and campus drives.
facilities|library,lab,labs,wifi,sports,canteen,facilities|The campus has a library, labs, Wi-Fi, sports grounds and a canteen.
class_start|classes start,class start,reopening,academic calendar,orientation|Classes usually begin in August.
contact|contact,phone number,email,helpline,address,location,office timings|Admission office: admissions@example.edu, 9 AM to 5 PM.
"""


def lambda_handler(event, context):
    rows = DATA.strip().splitlines()
    for row in rows:
        category, keywords, answer = row.split("|")
        table.put_item(Item={"category": category,
                             "keywords": keywords.split(","),
                             "answer": answer})
    return f"{len(rows)} categories loaded"

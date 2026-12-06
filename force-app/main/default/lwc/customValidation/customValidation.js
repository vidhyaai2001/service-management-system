import { LightningElement } from 'lwc';

export default class CustomValidation extends LightningElement {

     selectedCourse = '';
    selectedSubject = '';

      courseOptions = [
        { label: 'Java', value: 'Java' },
        { label: 'Salesforce', value: 'Salesforce' }
    ];

    subjectOptions = [];
      handleCourseChange(event) {
        this.selectedCourse = event.detail.value;

        if (this.selectedCourse === 'Java') {

            this.subjectOptions = [
                { label: 'Core Java', value: 'Core Java' },
                { label: 'Spring Boot', value: 'Spring Boot' },
                { label: 'JDBC', value: 'JDBC' }
            ];

        } else if (this.selectedCourse === 'Salesforce') {

            this.subjectOptions = [
                { label: 'Apex', value: 'Apex' },
                { label: 'LWC', value: 'LWC' },
                { label: 'SOQL', value: 'SOQL' }
            ];

        }

        this.selectedSubject = '';
    }
     handleSubjectChange(event) {
        this.selectedSubject = event.detail.value;
    }
    
    handleSubmit() {

        const inputs = this.template.querySelectorAll(
            'lightning-input'
        );

        let isValid = true;

        inputs.forEach(input => {
            if (!input.checkValidity()) {
                input.reportValidity();
                isValid = false;
            }
        });

        if (!isValid) {
            return;
        }

       console.log('All fields are valid');
    }

    handleAgeChange(event) {
    const age = event.target.value;

    if (age && age < 18) {
        event.target.setCustomValidity(
            'Age must be 18 or above'
        );
    } else {
        event.target.setCustomValidity('');
    }

    event.target.reportValidity();
}
}
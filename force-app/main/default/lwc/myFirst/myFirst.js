import { LightningElement, wire, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { publish, MessageContext } from 'lightning/messageService';
import ACCOUNT_MESSAGE_CHANNEL from '@salesforce/messageChannel/AccountMessageChannel__c';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';

import getAccounts from '@salesforce/apex/AccountController.getAccounts';
import { deleteRecord } from 'lightning/uiRecordApi';
import { updateRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import getAccountCount from '@salesforce/apex/AccountController.getAccountCount';

import { getObjectInfo } from 'lightning/uiObjectInfoApi';

import ACCOUNT_OBJECT from '@salesforce/schema/Account';
import { getRecordUi } from 'lightning/uiRecordApi';


const columns = [
    { label: 'Name', fieldName: 'Name',sortable: true },
    { label: 'Phone', fieldName: 'Phone',sortable: true },
    { label: 'Industry', fieldName: 'Industry',sortable: true },

//     {
//     label: 'Action',
//     type: 'customButton',
//     typeAttributes: {
//         label: 'Click Me'
//     }
// },
    {
        type: 'action',
        typeAttributes: {
            rowActions: [
                { label: 'View', name: 'view' },
                { label: 'Edit', name: 'edit' },
                { label: 'Delete', name: 'delete' }
            ]
        }
    }
];


//import { createRecord } from 'lightning/uiRecordApi';

//import createAccount from '@salesforce/apex/AccountController.createAccount';
//import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
// import getAccounts from '@salesforce/apex/AccountController.getAccounts';
// import { refreshApex } from '@salesforce/apex';
// import updateAccount from '@salesforce/apex/AccountController.updateAccount';

import NAME_FIELD from '@salesforce/schema/Account.Name';
import PHONE_FIELD from '@salesforce/schema/Account.Phone';
import INDUSTRY_FIELD from '@salesforce/schema/Account.Industry';


export default class MyFirst extends NavigationMixin(LightningElement) {

         fieldss = [
        NAME_FIELD,
        PHONE_FIELD,
            INDUSTRY_FIELD
    ];
      accounts = [];
      allAccounts = [];
    columns = columns;
    wiredAccountsResult;

    showEditForm = false;
    editName = '';
    editRecordId;
    editPhone = '';
    showDeleteModal = false;
    deleteRecordId;

    isEditMode = false;

    sortedBy;
    sortedDirection = 'asc';

    selectedIndustry = '';
    industryOptions = [
    { label: 'All', value: '' },
    { label: 'Biotechnology', value: 'Biotechnology' },
    { label: 'Electronics', value: 'Electronics' },
    { label: 'Energy', value: 'Energy' }
];

    selectedRows = [];

    //showPhone = true;
    pageSize = 5;
offsetValue = 0;

    totalRecords = 0;

    @api recordId;
        nameField = NAME_FIELD;
    phoneField = PHONE_FIELD;
    industryField = INDUSTRY_FIELD;

    

    @wire(getAccountCount)
wiredAccountCount({ data, error }) {
    if (data !== undefined) {
        this.totalRecords = data;
    } else if (error) {
        console.error(error);
    }
}

    @wire(getAccounts, {
    pageSize: '$pageSize',
    offsetValue: '$offsetValue'
})
wiredAccounts(result) {

    this.wiredAccountsResult = result;

    if (result.data) {
        this.accounts = result.data;
        //this.allAccounts = result.data;
    } else if (result.error) {
        console.error(result.error);
    }
}

@wire(MessageContext)
messageContext;

async handleUpdate() {
    // Apex se record update
    await updateAccount({
        accountId: this.recordId
    });

    // Salesforce UI ko notify
    await notifyRecordUpdateAvailable([
        { recordId: this.recordId }
    ]);
}
 @wire(getObjectInfo, {
        objectApiName: ACCOUNT_OBJECT
    })
    objectInfo;

     @wire(getRecordUi, {
        recordIds: '$recordId',
        layoutTypes: ['Full'],
        modes: ['View']
    })
    recordUi;
    
 get recordData() {
        return this.recordUi.data;
    }

    get recordTypes() {
        if (!this.objectInfo.data) {
            return [];
        }

        return Object.values(
            this.objectInfo.data.recordTypeInfos
        );
    }

    get defaultRecordTypeId() {
    if (!this.objectInfo.data) {
        return null;
    }

    return this.objectInfo.data.defaultRecordTypeId;
}

handlePublish() {
    console.log('Publishing message to AccountMessageChannel');
    const message = {
        text: 'Hello from Publisher'
    };

    publish(
        this.messageContext,
        ACCOUNT_MESSAGE_CHANNEL,
        message
    );
    console.log('End Publishing message to AccountMessageChannel');
}
     handleRowAction(event) {

        const actionName = event.detail.action.name;
        const row = event.detail.row;

        console.log("hello this is row action");

        if (actionName === 'edit') {
            console.log('hello i am edit');
            console.log('Edit:', row.Id);

            this.editRecordId = row.Id;
            this.editName = row.Name;
            this.editPhone = row.Phone;
            console.log('Edit name', this.editName);
            console.log('Edit phone', this.editPhone);

        this.showEditForm = true;
        
        }

        if (actionName === 'delete') {
            console.log('hello i am delete');
             this.deleteRecordId = row.Id;
             this.showDeleteModal = true;
        }

        
        if (actionName === 'view') {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: row.Id,
                objectApiName: 'Account',
                actionName: 'view'
            }
        });
    }

    }

    showSuccess() {
    const event = new ShowToastEvent({
        title: 'Success',
        message: 'Account saved successfully!',
        variant: 'success'
    });

    this.dispatchEvent(event);
}
    openNewAccount() {
    this[NavigationMixin.Navigate]({
        type: 'standard__objectPage',
        attributes: {
            objectApiName: 'Account',
            actionName: 'new'
        }
    });
}
// handleSuccess(event) {
//     console.log('New Account Id:', event.detail.id);

//     // this.dispatchEvent(
//     //     new ShowToastEvent({
//     //         title: 'Success',
//     //         message: 'Account created successfully',
//     //         variant: 'success'
//     //     })
//     // );
// }

connectedCallback() {
    console.log('Record Id:', this.recordId);
}
openAccountList() {
    this[NavigationMixin.Navigate]({
        type: 'standard__objectPage',
        attributes: {
            objectApiName: 'Account',
            actionName: 'list'
        }
    });
}
openWebsite() {
    this[NavigationMixin.Navigate]({
        type: 'standard__webPage',
        attributes: {
            url: 'https://www.google.com'
        }
    });
}
    async deleteAccount(recordId) { 
    try {
        await deleteRecord(recordId);

        console.log('Account deleted');

        await refreshApex(this.wiredAccountsResult);

    } catch (error) {
        console.error(error);
    }
}



handlePhoneColumn(event) {
    this.showPhone = event.target.checked;
}

handleNameChange(event) {
    this.editName = event.target.value;
}
handlePhoneChange(event) {
    this.editPhone = event.target.value;
}

async handleEditSave() {

    const fields = {
        Id: this.editRecordId,
        Name: this.editName,
        Phone: this.editPhone
    };

    try {

        await updateRecord({ fields });

        this.showEditForm = false;

        await refreshApex(this.wiredAccountsResult);

        console.log('Account updated successfully');

        this.dispatchEvent(
    new ShowToastEvent({
        title: 'Success',
        message: 'Account updated successfully',
        variant: 'success'
    })
);

    } catch (error) {
        console.error(error);

         this.dispatchEvent(
        new ShowToastEvent({
            title: 'Error',
            message: 'Failed to update Account',
            variant: 'error'
        })
    );
    }
}

handleEditCancel() {
    this.showEditForm = false;
}

async handleDeleteConfirm() {

    try {
        await deleteRecord(this.deleteRecordId);

        this.showDeleteModal = false;
        this.deleteRecordId = undefined;

        await refreshApex(this.wiredAccountsResult);

        this.dispatchEvent(
    new ShowToastEvent({
        title: 'Success',
        message: 'Account deleted successfully',
        variant: 'success'
    })
);

    } catch (error) {
        console.error(error);

        this.dispatchEvent(
    new ShowToastEvent({
        title: 'Error',
        message: 'Failed to delete Account',
        variant: 'error'
    })
);
    }
}

handleDeleteCancel() {
    this.showDeleteModal = false;
    this.deleteRecordId = undefined;
}

handleSort(event) {

    this.sortedBy = event.detail.fieldName;
    this.sortedDirection = event.detail.sortDirection;

    this.accounts = [...this.accounts].sort((a, b) => {

        let valueA = a[this.sortedBy] || '';
        let valueB = b[this.sortedBy] || '';

        if (this.sortedDirection === 'asc') {
            return valueA > valueB ? 1 : -1;
        }

        return valueA < valueB ? 1 : -1;
    });
}

handleSearch(event) {
    this.searchKey = event.target.value.toLowerCase();
    this.applyFilters();
}

handleIndustryChange(event) {
    this.selectedIndustry = event.detail.value;
    this.applyFilters();
}

applyFilters() {

    this.accounts = this.allAccounts.filter(account => {

        const nameMatch =
            account.Name &&
            account.Name.toLowerCase().includes(this.searchKey);

        const industryMatch =
            this.selectedIndustry === '' ||
            account.Industry === this.selectedIndustry;

        return nameMatch && industryMatch;
    });
}

handleRowSelection(event) {

    this.selectedRows = event.detail.selectedRows;

    const selectedIds = this.selectedRows.map(row => row.Id);

    console.log('Selected IDs:', selectedIds);

     if (this.selectedRows.length > 0) {
        const row = this.selectedRows[0];

        const message = {
            accountId: row.Id,
            accountName: row.Name
        };

        publish(
            this.messageContext,
            ACCOUNT_MESSAGE_CHANNEL,
            message
        );
    }
}

async handleBulkDelete() {

    const selectedIds = this.selectedRows.map(row => row.Id);

    if (selectedIds.length === 0) {
        console.log('No rows selected');
        return;
    }

    try {

        await Promise.all(
            selectedIds.map(recordId =>
                deleteRecord(recordId)
            )
        );

        this.selectedRows = [];

        await refreshApex(this.wiredAccountsResult);

        console.log('Selected accounts deleted');

    } catch (error) {
        console.error(error);
    }
}

handleNext() {
    this.offsetValue += this.pageSize;
}

handlePrevious() {
    if (this.offsetValue > 0) {
        this.offsetValue -= this.pageSize;
    }
}
get isPreviousDisabled() {
    return this.offsetValue === 0;
}

get isNextDisabled() {
    return this.offsetValue + this.pageSize >= this.totalRecords;
}

handleSubmit(event) {
    event.preventDefault();

    const fields = event.detail.fields;
        
    console.log('Fields before save:', fields);

    this.template
        .querySelector('lightning-record-edit-form')
        .submit(fields);
}

handleError(event) {
    console.error('Error:', event.detail);

    this.dispatchEvent(
        new ShowToastEvent({
            title: 'Error',
            message: 'Account save failed',
            variant: 'error'
        })
    );
}

handleEdit() {
    this.isEditMode = true;
}

handleCancel() {
    this.isEditMode = false;
}

handleSuccess() {
    this.isEditMode = false;
}
// connectedCallback() {
//     console.log('Component Loaded');
// }

// renderedCallback() {
//     console.log('Component Rendered');
// }

// disconnectedCallback() {
//     console.log('Component Removed');
// }

// handleSearch(event) {

//     const searchKey = event.target.value.toLowerCase();

//     this.accounts = this.allAccounts.filter(account =>
//         account.Name &&
//         account.Name.toLowerCase().includes(searchKey)
//     );
// }

// handleIndustryChange(event) {

//     this.selectedIndustry = event.detail.value;

//     if (this.selectedIndustry === '') {
//         this.accounts = [...this.allAccounts];
//         return;
//     }

//     this.accounts = this.allAccounts.filter(account =>
//         account.Industry === this.selectedIndustry
//     );
// }

//   const fields = {
//     Name: 'ABC Company',
//     Phone: '9999999999'
// };

// const recordInput = {
//     apiName: 'Account',
//     fields: fields
// };
//     handleCreate() {

//     createAccount({
//         accountName: this.accountName,
//         phone: this.phone
//     })
//     .then(() => {
//         console.log('Account Created');
//     })
//     .catch(error => {
//         console.log(error);
//     });
// }

// handleNameChange(event) {
//     this.accountName = event.target.value;
// }

// handlePhoneChange(event) {
//     this.phone = event.target.value;
// }

    // @api recordId;

    // recordData;
    // accounts;
    // isLoading = false;
    // error;
    // searchKey = '';
    // wiredResult;

// @wire(getAccounts, { searchKey: '$searchKey' })
// wiredAccounts(result) {
//     this.wiredResult = result;

//     if (result.data) {
//         this.accounts = result.data;
//     } else if (result.error) {
//         this.error = result.error;
//     }
// }

// handleUpdate(event) {

//     const accountId = event.target.dataset.id;

//     updateAccount({
//         accountId: accountId,
//         newName: 'Updated Account'
//     })
//     .then(() => {
//         return refreshApex(this.wiredResult);
//     })
//     .catch(error => {
//         this.error = error;
//     });
// }

// handleSearch(event) {
//     this.searchKey = event.target.value;
// }

// isLoading = false;

// handleSearchClick() {

//     this.isLoading = true;

//     getAccounts({
//         searchKey: this.searchKey
//     })
//     .then(result => {
//         this.accounts = result;
//     })
//     .catch(error => {
//         this.error = error;
//     })
//     .finally(() => {
//         this.isLoading = false;
//     });
// }



    // get accountName() {
    //     return getFieldValue(this.recordData, NAME_FIELD);
    // }

    // get accountPhone() {
    //     return getFieldValue(this.recordData, PHONE_FIELD);
    // }

    // get accountIndustry() {
    //     return getFieldValue(this.recordData, INDUSTRY_FIELD);
    // }

//     name = '';
//     email = '';
//     age = '';
//     course = '';
//     phone = '';
//     submitted = false;
//     students = [
//     { id: 1, name: 'Vidhya', course: 'Salesforce' },
//     { id: 2, name: 'Rahul', course: 'Java' },
//     { id: 3, name: 'Priya', course: 'Apex' }
// ];

//     @track student = {
//         name: 'Vidhya',
//         age: 34,
//         course: 'Salesforce'
//     };

//     showStudents = true;
//     toggleStudents() {
//         this.showStudents = !this.showStudents;
//     }

//     handleNameChange(event){
//         this.name = event.target.value;
//     }

//     handleEmailChange(event){
//         this.email = event.target.value;
//     }

//     handleAgeChange(event){
//         this.age = event.target.value;
//     }  
    
//     handleCourseChange(event) {
//     this.course = event.target.value;
//    }
//     handlePhoneChange(event){
//         this.phone = event.target.value;
//     }
//     handleSubmit(){
//         // const userDetails = {
//         //     name: this.name,
//         //     email: this.email,
//         //     age: this.age
//         // };
//         const inputs = this.template.querySelectorAll('lightning-input');

//         let isValid = true;
//         inputs.forEach(input => {
//             if(!input.checkValidity()){
//                 input.reportValidity();
//                 isValid = false;
//             }
//         });

//         if(!isValid){
//             return;
//         }

//         console.log(this.name);
//         console.log(this.email);
//         console.log(this.age);
//         console.log(this.course);
//         console.log(this.phone);

//         this.submitted = true;
//     }
//     get studentName() {
//     return this.name.toUpperCase();
// }

// get studentAgeMessage() {
//     if (this.age >= 18) {
//         return 'Adult Student';
//     }

//     return 'Minor Student';
// }

// handleCallChild() {

//     const child = this.template.querySelector('c-student-card');

//     child.showMessage();

// }

// handleChange() {
//         this.student.name = 'Rahul';
//     }
   
 }
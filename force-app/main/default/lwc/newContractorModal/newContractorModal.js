import { LightningElement, track, api } from 'lwc';
import createSubContractor from '@salesforce/apex/AccountMainContractorController.createSubContractor';
import checkExistingApplication from '@salesforce/apex/AccountMainContractorController.checkExistingApplication';
import getMCDepotDetails from '@salesforce/apex/MainContractorController.getMCDepotDetails';
import getEndUserMCDepotDetails from '@salesforce/apex/MainContractorController.getEndUserMCDepotDetails';
import getRolePicklistValues from '@salesforce/apex/AccountMainContractorController.getRolePicklistValues';
import prefferLanguage from '@salesforce/apex/ConnectAppController.prefferLanguage';
export default class NewContractorModal extends LightningElement {
    spinner = false;
    @track collectDetails = {};
    @track depotList = [];
    @track prefferLanguageList = [];
    @track depotOptions = [];
    @track relatedDepotOptions = [];
    @track selectedDepotName;
    @track roleOptions = [];

    parsedResultForDepot = [];
    @track showCortexNumber = false;

    firstName;
    lastName;
    email;
    phone;
    selectedDepot;
    SelectEndUser;
    selectedRole;
    preferredLanguage;
    successResult = false;
    errorResult = false;
    duplicationResult = false;
    duplicationDriverId;
    duplicationDriverName;
    isEngagedDriver = false;
    isOnboardingDriver = false;
    informationPage = true;
    @api recordid;


    connectedCallback() {
        const style = document.createElement('style');
        style.innerText = `
                    .phoneValid input{
                        padding-left: 35px;
                    }

                `;

        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);

        this.spinner = true;
        getEndUserMCDepotDetails({ contactId: this.recordid })
            .then((result) => {
                this.parsedResultForDepot = JSON.parse(result);

                const uniqueDepotNames = new Set();
                var uniqueEndUser = {};
                this.parsedResultForDepot.forEach(item => {
                    if (item.End_User_Account__c) {
                        if (uniqueEndUser[item.End_User_Account__c] == undefined) {
                            uniqueDepotNames.add(item);
                            uniqueEndUser[item.End_User_Account__c] = item;
                        }
                    }
                });
                this.depotOptions = Array.from(uniqueDepotNames).map(item => ({ label: item.End_User_Account__r.Name, value: item.End_User_Account__c }));


            })
            .catch((error) => {
                console.log('Error:', error);
                this.spinner = false;
            });

        getMCDepotDetails({ contactId: this.recordid })
            .then((response) => {
                if (response != null) {
                    var depotResult = JSON.parse(response);
                    for (var i = 0; i < depotResult.length; i++) {
                        this.collectdepots = {
                            'label': depotResult[i].label,
                            'value': depotResult[i].value
                        };
                        this.depotList = [...this.depotList, this.collectdepots];
                        this.spinner = false;
                    }
                }

            })
            .catch((error) => {
                console.log('Error:', error);
                this.spinner = false;
            });

        prefferLanguage()
            .then((response) => {
                var prefferLanguageResult = JSON.parse(response);
                for (var i = 0; i < prefferLanguageResult.length; i++) {
                    this.collectprefferLanguage = {
                        'label': prefferLanguageResult[i],
                        'value': prefferLanguageResult[i]
                    };
                    this.prefferLanguageList = [...this.prefferLanguageList, this.collectprefferLanguage];
                    this.spinner = false;
                }

            })
            .catch((error) => {
                console.log('Error:', error);
                this.spinner = false;
            });


        getRolePicklistValues({ contactId: this.recordid })
            .then(data => {

                this.roleOptions = [{ label: 'None', value: '' }];
                this.roleOptions = this.roleOptions.concat(data.map(role => {
                    return { label: role, value: role };
                }));
            })
            .catch(error => {
                console.error('Error fetching role picklist values:', error);
            });


    }
    onchangeSCDetails(event) {
        if (event.target.name === 'phone') {
            let phoneNum = event.target.value.trim();
            // if (phoneNum.charAt(3) === '0') {
            //     phoneNum = '+44' + phoneNum.slice(4).replace(/\s/g, '');
            // }
            phoneNum = this.convertPhoneNumber(phoneNum);
            this.collectDetails[event.target.name] = phoneNum;

        } else {
            this.collectDetails[event.target.name] = event.target.value;
        }
        if (event.target.name === 'SelectEndUser') {
            const selectedEndUser = event.detail.value;
            console.log('selectedEndUser-->', selectedEndUser);
            console.log('depotOptions-->', JSON.stringify(this.depotOptions));
            if (selectedEndUser) {

                const filteredDepots = this.parsedResultForDepot.filter(item =>
                    item.End_User_Account__c && item.End_User_Account__c === selectedEndUser
                );

                this.relatedDepotOptions = filteredDepots.map(item => ({ label: item.Name, value: item.Id }));

                const endUserName = this.depotOptions.find(
                    option => option.value === selectedEndUser
                );
                console.log('endUserName-->', endUserName);
                console.log('endUserName.label-->', endUserName.label);
                if (endUserName && endUserName.label === 'Amazon') {
                    this.showCortexNumber = true;
                }else{
                    this.showCortexNumber = false;
                }

            } else {
                this.relatedDepotOptions = [];
            }
        }

        if (event.target.name === 'role') {
            this.collectDetails[event.target.name] = event.target.value;
        }

        if (event.target.name === 'existingDriver') {
            this.collectDetails[event.target.name] = event.target.checked;
        }
    }

    submitSubContractor() {
        this.responseMessage = '';
        let allFieldsValid = true;
        console.log('JSON.stringify(this.collectDetails)-->', JSON.stringify(this.collectDetails));
        const inputFields = this.template.querySelectorAll('.firstNameValid,.lastNameValid,.phoneValid,.emailValid,.SelectEndUserValid,.depotValid,.plValid,.roleValid');

        inputFields.forEach(inputField => {
            let value = inputField.value;

            if (!inputField.classList.contains('depotValid') && !inputField.classList.contains('plValid') && !inputField.classList.contains('SelectEndUserValid')) {
                value = value.trim();
            }
            inputField.value = value;
            inputField.reportValidity();
            if (!inputField.checkValidity()) {
                allFieldsValid = false;
                inputField.focus();
            }

            if (inputField.name === 'phone') {
                const phoneNum = value.trim();
                if (phoneNum === '+44') {
                    inputField.setCustomValidity('Please Confirm Phone Number');
                    inputField.reportValidity();
                    allFieldsValid = false;
                } else {
                    inputField.setCustomValidity('');
                }
            }

        });

        if (allFieldsValid) {

            this.spinner = true;
            this.collectDetails['contactId'] = this.recordid;

            // Check for Duplicate Driver 
            let duplicateFound;
            checkExistingApplication({ emailId: this.collectDetails['email'], contactId: this.recordid })
            .then((response) => {
                if (response) {
                    if (response.isDriverEngaged) {
                        // Case: Engaged
                        this.isEngagedDriver = true;
                        this.isOnboardingDriver = false;
                    } else {
                        // Case: In Progress (not Engaged or Disengaged)
                        this.isEngagedDriver = false;
                        this.isOnboardingDriver = true;
                    }
                    this.duplicationDriverId = '/mcsite/s/driver-profile?recordId='+response.driverId;
                    this.duplicationDriverName = response.driverName;
                    this.duplicationResult = true;
                    this.informationPage = false;
                    this.spinner = false;
                    duplicateFound =true;
                    return;
                } else {
                    
                    this.duplicationResult = false;    
                    setTimeout(() => {
                        createSubContractor({ SCDetails: JSON.stringify(this.collectDetails) })
                        .then((response) => {
                            console.log('response@@' + response);

                            if (response) {
                                this.successResult = true;

                            } else {
                                this.errorResult = true;
                            }
                            this.informationPage = false;
                            this.spinner = false;

                        })
                        .catch((error) => {
                            console.log('Error while createing the contractor: ', error);
                            this.errorResult = false;
                            this.spinner = false;
                        });
                    }, 100);
                }
            })
            .catch((error) => {
                console.error('Error while Checking for duplication: ', error);
                this.spinner = false;
            });
        }
    }
    inviteContractor() {
        this.informationPage = true;
    }

    handleFinish() {
        const finishEvent = new CustomEvent('finished', { detail: true });
        this.dispatchEvent(finishEvent);
    }

    convertPhoneNumber(phoneNum) {
        let convertedPhoneNum = '+44' +phoneNum.slice(-10);

        // Remove '+44' or '44' at the start
        // if (phoneNum.startsWith('+44')) {
        //     phoneNum = phoneNum.substring(3);
        // } else if (phoneNum.startsWith('44')) {
        //     phoneNum = phoneNum.substring(2);
        // }

        // // Handle different cases
        // if (phoneNum.startsWith('00')) {
        //     convertedPhoneNum = '+44' + phoneNum.substring(2); // Remove '00'
        // } else if (phoneNum.startsWith('0')) {
        //     convertedPhoneNum = '+44' + phoneNum.substring(1); // Remove leading '0'
        // } else {
        //     convertedPhoneNum = '+44' + phoneNum; // Assume missing country code
        // }

        console.log('convertedPhoneNum -->', convertedPhoneNum);
        return convertedPhoneNum;
    }

}
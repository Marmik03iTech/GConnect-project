import { LightningElement, track, api } from 'lwc';
import createSubContractor from '@salesforce/apex/MainContractorController.createSubContractor';
import getMCDepotDetails from '@salesforce/apex/MainContractorController.getMCDepotDetails';
import getEndUserMCDepotDetails from '@salesforce/apex/MainContractorController.getEndUserMCDepotDetails';
import prefferLanguage from '@salesforce/apex/ConnectAppController.prefferLanguage';
export default class NewContractorModal extends LightningElement {
    spinner = false;
    @track collectDetails = {};
    @track depotList = [];
    @track prefferLanguageList = [];
    @track depotOptions = [];
    @track relatedDepotOptions = [];
    @track selectedDepotName;

    parsedResultForDepot = [];

    firstName;
    lastName;
    email;
    phone = '+44';
    selectedDepot;
    SelectEndUser;
    preferredLanguage;
    successResult = false;
    informationPage = true;
    @api recordid;
    onchangeSCDetails(event)
    {
        console.log('event.target.name',event.target.name);
        if (event.target.name === 'phone') {
            let phoneNum = event.target.value.trim();
            // Remove leading '0' from the phone number if it starts with '+44 ' followed by '0'
            if ( phoneNum.charAt(3) === '0') {
                phoneNum = '+44' + phoneNum.slice(4).replace(/\s/g, ''); // Remove spaces and '0'
                console.log('OUTPUTphoneNum: ',phoneNum);
            }
            this.collectDetails[event.target.name] = phoneNum;
            
      
            
        } else {
            this.collectDetails[event.target.name] = event.target.value;
        }
        if (event.target.name === 'SelectEndUser') {
            const selectedEndUser = event.detail.value;
            console.log('selectedEndUser',selectedEndUser);
            if (selectedEndUser) {
                console.log('this.parsedResultForDepot',this.parsedResultForDepot);
                const filteredDepots = this.parsedResultForDepot.filter(item => 
                    item.End_User_Account__c && item.End_User_Account__c === selectedEndUser
                );
                console.log('filteredDepots',filteredDepots);
                this.relatedDepotOptions = filteredDepots.map(item => ({ label: item.Name, value: item.Id }));
                console.log('this.relatedDepotOptions',this.relatedDepotOptions);
            } else {
                this.relatedDepotOptions = [];
            }
        }
        if (event.target.name === 'existingDriver') {
            this.collectDetails[event.target.name] = event.target.checked;
        }
    }


    connectedCallback(){
        this.spinner = true;
        console.log('this.recordid',this.recordid);
        getEndUserMCDepotDetails({contactId:this.recordid})
            .then((result) => {
                 this.parsedResultForDepot = JSON.parse(result);
                console.log('Get Depot:--', this.parsedResultForDepot);
                
                const uniqueDepotNames = new Set();
								var uniqueEndUser={};
                this.parsedResultForDepot.forEach(item => {
										if (item.End_User_Account__c) {
												if(uniqueEndUser[item.End_User_Account__c]==undefined){
														uniqueDepotNames.add(item);
                                                        uniqueEndUser[item.End_User_Account__c]=item;
												}
                    }
                });
                // Convert set to array and format options
                this.depotOptions = Array.from(uniqueDepotNames).map(item => ({ label: item.End_User_Account__r.Name, value: item.End_User_Account__c }));
                console.log('this.depotOptions',this.depotOptions);
                 
            })
            .catch((error) => {
                console.log('Error:', error);
                this.spinner = false;
            });

        getMCDepotDetails({contactId:this.recordid})
            .then((response) => {
                console.log('after Update response:--', response);
                if(response != null){
                    var depotResult = JSON.parse(response);
                    for(var i=0;i<depotResult.length;i++){
                        this.collectdepots = {
                        'label': depotResult[i].label,
                        'value': depotResult[i].value
                    };
                    this.depotList = [...this.depotList, this.collectdepots];
                    this.spinner = false;
                    }            
                 }
                 console.log('this.depotList',this.depotList);
                 
            })
            .catch((error) => {
                console.log('Error:', error);
                this.spinner = false;
            });

         prefferLanguage()
                .then((response) => {               
                    console.log('response is-- ',response);
                    var prefferLanguageResult = JSON.parse(response);
                    for(var i=0;i<prefferLanguageResult.length;i++){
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
    }

    submitSubContractor(){
        this.responseMessage = '';
        console.log('record Id:-- ', this.recordid);
        // const isIsuredCorrect = [...this.template.querySelectorAll('.firstNameValid,.lastNameValid,.phoneValid,.emailValid,.depotValid,.plValid')]
        // .reduce((validSoFar, inputField) => {
        //     inputField.reportValidity();
        //     if (!inputField.checkValidity()) {
        //         inputField.focus(); // Set focus on the first invalid input field
        //     }
        //     return validSoFar && inputField.checkValidity();
        // }, true);
        let allFieldsValid = true;
        const inputFields = this.template.querySelectorAll('.firstNameValid,.lastNameValid,.phoneValid,.emailValid,.SelectEndUserValid,.depotValid,.plValid');

        inputFields.forEach(inputField => {
            console.log('Invalid field:', inputField.name);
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
                    // Set custom validity message for invalid phone format
                    inputField.setCustomValidity('Please Confirm Phone Number');
                    inputField.reportValidity(); // Report the custom validity
                    allFieldsValid = false; // Set allFieldsValid to false as the phone number is invalid
                } else {
                    // Reset custom validity message if phone number is valid
                    inputField.setCustomValidity('');
                }
            }

            console.log('allFieldsValid:', allFieldsValid);

        });

        if (allFieldsValid) 
        {

        this.spinner = true;
        
        this.collectDetails['contactId'] = this.recordid;
        console.log('collectDetails:-- 1', this.collectDetails);
        createSubContractor({SCDetails:JSON.stringify(this.collectDetails)})
            .then((response) => {
                console.log('after Update response:--', response);
                if(response){
                    this.successResult = true;
                    
                 }else{
                    this.successResult = false;
                 }
                 this.informationPage = false;
                this.spinner = false;

            })
            .catch((error) => {
                console.log('Error:', error);
                this.successResult = false;
                this.spinner = false;
            });
    }
}
inviteContractor()
{
    this.informationPage = true;
}   
handleFinish() {
    console.log('calling from child');
    // Fire a custom event to notify the parent component that "Finish" button is clicked
    const finishEvent = new CustomEvent('finished', { detail: true });
    this.dispatchEvent(finishEvent);
}

}
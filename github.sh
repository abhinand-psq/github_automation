#!/bin/bash
#**************************************
#auther=abhinand
#content=fetch and add users into and of github collaberator
#**************************************

#owner and token are export from the current cmd seesion to keep the security 
OWNER=$owner
TOKEN=$token


if [[ -z $OWNER && -z $TOKEN ]]; then
	echo "username or token is not provided"
	exit 1
fi	


function helper {
if [[ "$#" -lt 1 ]]; then
        echo "need atleast 1 parameters"
        exit 1
fi
}

helper "$@"

function fetchinfo {
REPO=$1
curl -L \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer $TOKEN" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  https://api.github.com/repos/$OWNER/$REPO/collaborators
}

function getsingleuser {
REPO=$1
USERNAME=$2
STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
      -H "Accept: application/vnd.github+json" \
      -H "Authorization: Bearer $TOKEN" \
      -H "X-GitHub-Api-Version: 2022-11-28" \
      "https://api.github.com/repos/$OWNER/$REPO/collaborators/$USERNAME")
# Check the status code variable, not a property
    if [[ "$STATUS" == "204" ]]; then
         echo "User $USERNAME is a collaborator (Authorized)"
    elif [[ "$STATUS" == "404" ]]; then
	    echo adding a new user......
	adduser=$(curl -L \
  	  -X PUT \
  	  -H "Accept: application/vnd.github+json" \
 	  -H "Authorization: Bearer $TOKEN" \
	  -H "X-GitHub-Api-Version: 2022-11-28" \
	   https://api.github.com/repos/$OWNER/$REPO/collaborators/$USERNAME \
	   -d '{"permission":"pull"}')
		   respo=$(echo $adduser | jq -r '.status')
		   if [[ $respo == "403"  ]]; then
			   echo $adduser | jq -r '.message'
		   else 
                                 
			   echo  $adduser
		   fi
    else
         echo " oops unexpected error happend"
    fi 
}


response=$(fetchinfo $1)
filteredres=$(echo "$response" | jq -r '.[] |  select(.site_admin==false) | .login')
echo "the total number of users are $filteredres"

#check if the argument have a two values ,if it have two values then we have to chekc whether the user is avialable or not as collaborator
if [[ $2 ]]; then
	echo entering $1 $2
	singleuser=$(getsingleuser $1 $2)
        echo $singleuser
fi

echo 


